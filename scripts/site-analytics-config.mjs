// scripts/site-analytics-config.mjs v1.8.147
// SysMaster-Pro 落地页 GA4 配置：环境变量解析、衡量 ID 校验、回退决策与代码注入（纯逻辑，无 IO）。
//
// 设计要点：
//   1. 衡量 ID 只来自部署环境变量 GA_MEASUREMENT_ID，源码与页面模板均不含真实 ID；
//   2. ID 缺失或格式非法时回退为「关闭分析」——整块移除统计脚本，落地页仍可自包含运行；
//   3. 注入依赖显式占位符，占位符缺失或重复即视为模板损坏并抛错，避免静默丢失统计。
//
// 纯函数单元（便于在 build-site.mjs 中编排，也便于单独测试）：
//   parseEnv / resolveAnalyticsConfig / renderGaSnippet / injectGaSnippet / findHardcodedGaIds

/** 页面模板中的注入占位符，由构建脚本替换；勿手工填入任何 ID。 */
export const GA_PLACEHOLDER = '<!-- @GA_SNIPPET@ -->';

/** 承载衡量 ID 的环境变量名。 */
export const GA_ENV_KEY = 'GA_MEASUREMENT_ID';

/** 可选显式开关变量名，设为 0 / false / no / off 时强制关闭统计。 */
export const GA_ENABLED_ENV_KEY = 'GA_ENABLED';

/** GA4 衡量 ID 格式：G- 前缀 + 4~20 位大写字母或数字。 */
export const GA_ID_PATTERN = /^G-[A-Z0-9]{4,20}$/;

/**
 * 源码泄漏检测用的 ID 模式。
 * 注意：占位写法 `G-XXXXXXXXXX` 中的 X 属于 A-Z，会被本模式命中，
 * 因此需配合 findHardcodedGaIds 中的「重复字符占位符」过滤，勿只靠调整阈值。
 */
export const GA_ID_SCAN_PATTERN = /\bG-[A-Z0-9]{6,20}\b/g;

/**
 * 占位符形态：G- 后为同一字符连续重复 ≥6 次（如 G-XXXXXXXXXX）。
 * 真实 GA4 ID 由 Google 随机生成，不可能是单一字符重复，
 * 故据此把文档里的格式示例与真实硬编码区分开。
 */
const GA_ID_PLACEHOLDER_PATTERN = /^G-(.)\1{5,}$/;

/** 视为「关闭」的开关取值。 */
const FALSY_FLAG = new Set(['0', 'false', 'no', 'off']);

function escapeRegExp(text) {
  return text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

/**
 * 解析 .env 文本为键值对象。
 * 支持 `#` 注释、空行、`KEY=VALUE`、单/双引号包裹值、引号外行内注释。
 * 非法行（非 `KEY=VALUE`）静默跳过，不中断构建。
 * @param {string} text .env 文件内容
 * @returns {Record<string,string>}
 */
export function parseEnv(text) {
  const result = {};
  if (!text) return result;
  for (const rawLine of String(text).split(/\r?\n/)) {
    const line = rawLine.trim();
    if (!line || line.startsWith('#')) continue;
    const eq = line.indexOf('=');
    if (eq <= 0) continue;
    const key = line.slice(0, eq).trim();
    if (!/^[A-Za-z_][A-Za-z0-9_]*$/.test(key)) continue;
    const rawValue = line.slice(eq + 1).trim();
    const quoted = /^(['"])([\s\S]*)\1$/.exec(rawValue);
    if (quoted) {
      result[key] = quoted[2];
    } else {
      const commentAt = rawValue.indexOf(' #');
      result[key] = commentAt >= 0 ? rawValue.slice(0, commentAt).trim() : rawValue;
    }
  }
  return result;
}

/**
 * 决策 GA4 配置：读取环境变量 → 校验 → 缺失/非法时回退。
 *
 * 回退语义（均不抛错，交由调用方按 strict 决定是否失败）：
 *   - disabled：GA_ENABLED 显式关闭；
 *   - missing ：GA_MEASUREMENT_ID 未配置（空串也算缺失）；
 *   - invalid ：配置存在但不符合 G-XXXXXXXXXX 格式；
 *   - ok      ：校验通过。
 *
 * 出于信息安全，任何分支都不回显原始变量值。
 * @param {Record<string,string|undefined>} source 合并后的变量来源（.env + 进程环境）
 * @returns {{enabled:boolean, measurementId:string|null, reason:string, message:string}}
 */
export function resolveAnalyticsConfig(source = {}) {
  const measurementId = (source[GA_ENV_KEY] ?? '').trim();
  const enabledFlag = (source[GA_ENABLED_ENV_KEY] ?? '').trim().toLowerCase();

  if (FALSY_FLAG.has(enabledFlag)) {
    return {
      enabled: false,
      measurementId: null,
      reason: 'disabled',
      message: `${GA_ENABLED_ENV_KEY}="${enabledFlag}"，已按显式配置关闭统计。`,
    };
  }

  if (!measurementId) {
    return {
      enabled: false,
      measurementId: null,
      reason: 'missing',
      message: `未配置 ${GA_ENV_KEY}，本次构建不注入统计脚本（落地页保持自包含）。`,
    };
  }

  if (!GA_ID_PATTERN.test(measurementId)) {
    return {
      enabled: false,
      measurementId: null,
      reason: 'invalid',
      message: `${GA_ENV_KEY} 格式非法：应为 G- 加 4~20 位大写字母或数字（G-XXXXXXXXXX），已回退为不注入统计脚本。`,
    };
  }

  return {
    enabled: true,
    measurementId,
    reason: 'ok',
    message: `${GA_ENV_KEY} 校验通过。`,
  };
}

/**
 * 生成 GA4 注入片段；measurementId 为空时返回空串（表示不注入）。
 * @param {string|null|undefined} measurementId 已通过校验的衡量 ID
 * @returns {string} 可直接嵌入 HTML 的片段（多行以换行拼接）
 */
export function renderGaSnippet(measurementId) {
  if (!measurementId) return '';
  if (!GA_ID_PATTERN.test(measurementId)) {
    throw new Error(`renderGaSnippet: 衡量 ID 不符合 ${GA_ID_PATTERN}，拒绝生成片段。`);
  }
  return [
    '<!-- Google Analytics 4：衡量 ID 由构建时环境变量注入，源码内不保存真实 ID -->',
    `<script async src="https://www.googletagmanager.com/gtag/js?id=${measurementId}"></script>`,
    '<script>',
    '  window.dataLayer = window.dataLayer || [];',
    '  function gtag() { dataLayer.push(arguments); }',
    "  gtag('js', new Date());",
    `  gtag('config', '${measurementId}');`,
    '</script>',
  ].join('\n');
}

/**
 * 用片段替换模板占位符。片段为空时删除占位符所在整行，保持产物整洁。
 * 占位符必须恰好出现一次，否则抛错（模板损坏时不应静默产出无统计的页面）。
 * @param {string} html 模板 HTML
 * @param {string} snippet renderGaSnippet 的产物
 * @returns {string} 处理后的 HTML
 */
export function injectGaSnippet(html, snippet) {
  const occurrences = html.split(GA_PLACEHOLDER).length - 1;
  if (occurrences !== 1) {
    throw new Error(`模板占位符 ${GA_PLACEHOLDER} 应恰好出现 1 次，实际 ${occurrences} 次。`);
  }
  if (!snippet) {
    return html.replace(new RegExp(`^[\\t ]*${escapeRegExp(GA_PLACEHOLDER)}[\\t ]*\\r?\\n?`, 'm'), '');
  }
  return html.replace(GA_PLACEHOLDER, snippet);
}

/**
 * 检测文本中是否残留硬编码的 GA4 衡量 ID。
 * 会过滤 `G-XXXXXXXXXX` 这类重复字符占位写法，避免文档中的格式示例被误判为泄漏。
 * @param {string} text 待检查文本
 * @returns {string[]} 去重后的真实 ID 列表（空数组表示干净）
 */
export function findHardcodedGaIds(text) {
  const matches = String(text ?? '').match(GA_ID_SCAN_PATTERN) ?? [];
  return [...new Set(matches)].filter((id) => !GA_ID_PLACEHOLDER_PATTERN.test(id));
}
