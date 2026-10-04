// scripts/build-site.mjs v1.8.144
// 构建 SysMaster-Pro 落地页：把 site/ 模板复制到输出目录，并把部署环境中的
// GA4 衡量 ID 注入模板占位符。源码与模板内不保存任何真实 ID。
//
// 用法：
//   node scripts/build-site.mjs                    # 输出到 site_dist
//   node scripts/build-site.mjs --out public       # 自定义输出目录
//   node scripts/build-site.mjs --strict           # 配置缺失/非法时退出 1（CI 用）
//   node scripts/build-site.mjs --allow-hardcoded  # 放行源码硬编码 ID 告警
//
// 变量来源优先级：进程环境变量 > 仓库根 .env（.env 已 gitignore，不入库）。

import {
  cpSync,
  existsSync,
  readFileSync,
  readdirSync,
  rmSync,
  writeFileSync,
} from 'node:fs';
import { dirname, isAbsolute, join, relative, resolve, sep } from 'node:path';
import { fileURLToPath } from 'node:url';
import {
  GA_PLACEHOLDER,
  findHardcodedGaIds,
  injectGaSnippet,
  parseEnv,
  renderGaSnippet,
  resolveAnalyticsConfig,
} from './site-analytics-config.mjs';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');

/** 只扫描这些扩展名的文本文件，避免把二进制误判为硬编码 ID。 */
const TEXT_EXTENSIONS = new Set([
  '.html', '.css', '.js', '.mjs', '.json', '.md', '.txt', '.xml', '.webmanifest',
]);

function parseArgs(argv) {
  const args = { out: 'site_dist', src: 'site', strict: false, allowHardcoded: false };
  for (let i = 0; i < argv.length; i += 1) {
    const token = argv[i];
    if (token === '--out') args.out = argv[++i];
    else if (token === '--src') args.src = argv[++i];
    else if (token === '--strict') args.strict = true;
    else if (token === '--allow-hardcoded') args.allowHardcoded = true;
    else throw new Error(`未知参数：${token}（可用：--out --src --strict --allow-hardcoded）`);
  }
  return args;
}

/** 目标路径必须位于仓库内，且不得等于仓库根，避免误删源码目录。 */
function assertSafeOutputDir(outDir) {
  const rel = relative(ROOT, outDir);
  if (!rel || rel.startsWith('..') || isAbsolute(rel)) {
    throw new Error(`输出目录必须位于仓库内且非仓库根：${outDir}`);
  }
}

/** 合并 .env 与进程环境变量；进程环境变量优先，undefined 不覆盖已有值。 */
function collectEnvSource() {
  const dotEnvPath = join(ROOT, '.env');
  const fromFile = existsSync(dotEnvPath) ? parseEnv(readFileSync(dotEnvPath, 'utf8')) : {};
  const fromProcess = Object.fromEntries(
    Object.entries(process.env).filter(([, value]) => value != null),
  );
  return { ...fromFile, ...fromProcess };
}

/** 递归收集目录内的文本文件相对路径。 */
function listTextFiles(dir, base = dir) {
  const files = [];
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const full = join(dir, entry.name);
    if (entry.isDirectory()) {
      files.push(...listTextFiles(full, base));
    } else if (entry.name.endsWith('.nojekyll') || TEXT_EXTENSIONS.has(extnameOf(entry.name))) {
      files.push(relative(base, full).split(sep).join('/'));
    }
  }
  return files;
}

function extnameOf(name) {
  const dot = name.lastIndexOf('.');
  return dot >= 0 ? name.slice(dot).toLowerCase() : '';
}

/** 扫描源码目录，查找硬编码的 GA4 衡量 ID。 */
function scanHardcodedIds(srcDir) {
  const findings = [];
  for (const relPath of listTextFiles(srcDir)) {
    const ids = findHardcodedGaIds(readFileSync(join(srcDir, relPath), 'utf8'));
    if (ids.length > 0) findings.push({ file: relPath, ids });
  }
  return findings;
}

function main() {
  const args = parseArgs(process.argv.slice(2));
  const srcDir = resolve(ROOT, args.src);
  const outDir = resolve(ROOT, args.out);

  if (!existsSync(join(srcDir, 'index.html'))) {
    throw new Error(`模板缺失：${join(srcDir, 'index.html')}`);
  }
  assertSafeOutputDir(outDir);
  if (outDir === srcDir) {
    throw new Error('输出目录不得与模板目录相同，避免原地覆盖源码。');
  }

  const config = resolveAnalyticsConfig(collectEnvSource());
  const snippet = renderGaSnippet(config.measurementId);
  const template = readFileSync(join(srcDir, 'index.html'), 'utf8');
  if (!template.includes(GA_PLACEHOLDER)) {
    throw new Error(`模板 ${args.src}/index.html 缺少占位符 ${GA_PLACEHOLDER}。`);
  }

  rmSync(outDir, { recursive: true, force: true });
  cpSync(srcDir, outDir, { recursive: true });

  const outHtml = join(outDir, 'index.html');
  writeFileSync(outHtml, injectGaSnippet(template, snippet), 'utf8');

  const findings = scanHardcodedIds(srcDir);
  const copied = listTextFiles(outDir).length;

  console.log(`[build-site] 模板 ${args.src}/ -> 产物 ${args.out}/（${copied} 个文本文件）`);
  console.log(`[build-site] 统计配置：${config.message}`);
  console.log(
    config.enabled
      ? `[build-site] 已注入 GA4 脚本（${snippet.split('\n').length} 行）。`
      : '[build-site] 未注入统计脚本，产物为纯自包含页面。',
  );

  const failed = [];

  if (findings.length > 0) {
    const detail = findings.map((f) => `${f.file}: ${f.ids.join(', ')}`).join('; ');
    console.error(`[build-site] 源码存在硬编码衡量 ID：${detail}`);
    if (!args.allowHardcoded) {
      failed.push('源码硬编码衡量 ID（应改为部署环境变量注入）');
    }
  }

  if (args.strict && config.reason !== 'ok') {
    failed.push(`统计配置未就绪（${config.reason}）：${config.message}`);
  }

  if (failed.length > 0) {
    console.error(`[build-site] 构建失败：\n  - ${failed.join('\n  - ')}`);
    process.exit(1);
  }
  console.log('[build-site] 构建完成。');
}

try {
  main();
} catch (error) {
  console.error(`[build-site] 构建失败：${error instanceof Error ? error.message : error}`);
  process.exit(1);
}
