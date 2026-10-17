// check_version_consistency.mjs v1.8.148 — SysMaster-Pro 版本展示位一致性校验
//
// 单一权威源：pubspec.yaml 的 version 字段。本脚本核对所有对外展示版本号，
// 发现不一致即退出 1（CI 门禁失败），由 build.yml 与 release.yml 共同调用。
//
// 覆盖策略：对每个检查项收集文件内「全部」匹配到的版本号并去重，逐个与权威源比对。
// 因此同一文件内存在多处硬编码版本（如 prototype.html 的 4 处）也不会漏检——
// 这正是历史上 prototype 与落地页脱节 70+ 个版本却未被门禁发现的原因。
// 新增展示位时只需在 CHECKS 追加一条，无需改动校验逻辑。
//
// 有意豁免：CHANGELOG.md 只校验顶部小节（历史小节是版本记录本体，不可改写）；
// docs/ 下的「文档版本」字段是文档自身版本；site/DEPLOY.md 的 `app.js?v=X.Y.Z`
// 是命令示例文本而非展示位——三者均不参与校验。
import { readFileSync, existsSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');

function read(p) {
  const f = resolve(root, p);
  return existsSync(f) ? readFileSync(f, 'utf8') : null;
}

const pubspecVer = read('pubspec.yaml')?.match(/^version:\s*([^\s#]+)/m)?.[1];
if (!pubspecVer) {
  console.error('FAIL: 无法解析 pubspec.yaml 的 version 字段');
  process.exit(1);
}

/**
 * [标签, 文件, 匹配正则, onlyFirst]
 * 正则第 1 个捕获组必须是版本号。
 * onlyFirst=true 时只校验首个匹配，用于「同一文件内含大量非展示版本号」的文件：
 *   - CHANGELOG.md：历史小节是版本记录本体，只有顶部小节是当前版本
 *   - package-lock.json：根包版本在 "packages" 之前，其余为依赖包版本，不应校验
 */
const CHECKS = [
  ['README 徽章', 'README.md', /Version-v([\d.]+)/],
  ['README 页脚', 'README.md', /\*\*版本\*\*:\s*v([\d.]+)/],
  ['CHANGELOG 顶部版本', 'CHANGELOG.md', /^##\s*\[([\d.]+)\]/m, true],
  ['关于页 _appVersion', 'lib/screens/about_screen.dart', /_appVersion\s*=\s*'([\d.]+)'/],
  ['主界面版本标签', 'lib/ui/main_shell_layout.dart', /appVersion:\s*'v([\d.]+)'/],
  ['原型 APP_VERSION', 'prototype/js/app.js', /APP_VERSION\s*=\s*'([\d.]+)'/],
  ['原型页标题/徽章/页脚', 'prototype/prototype.html', /v(\d+\.\d+\.\d+)/],
  ['线框图版本徽章', 'prototype/wireframes.html', /v(\d+\.\d+\.\d+)/],
  ['落地页 softwareVersion', 'site/index.html', /"softwareVersion":\s*"([\d.]+)"/],
  ['落地页版本徽章', 'site/index.html', /id="versionBadge">v([\d.]+)</],
  ['落地页 APP_VERSION', 'site/app.js', /APP_VERSION\s*=\s*'([\d.]+)'/],
  ['Node 包版本', 'package.json', /^\s*"version":\s*"([\d.]+)"/m],
  ['Node lock 根包版本', 'package-lock.json', /"version":\s*"([\d.]+)"/, true],
  // Rust workspace 版本（M-01 引入第二个版本权威）。
  // 正则锚定 [workspace.package] 段：crate 级 manifest 用 `version.workspace = true`，
  // 不会被此处的 `^version = "x.y.z"` 命中，故只取 workspace 自身声明的那一个。
  ['Rust workspace 版本', 'Cargo.toml', /\[workspace\.package\][\s\S]*?\nversion = "([\d.]+)"/],
  // src-tauri 是**独立** workspace（自带 [workspace] 与 [workspace.package]），
  // 其版本不来自根 Cargo.toml，必须单独校验，否则会与权威源静默漂移。
  ['Tauri 宿主 workspace 版本', 'src-tauri/Cargo.toml', /\[workspace\.package\][\s\S]*?\nversion = "([\d.]+)"/],
  // Tauri 配置：version 字段 + 窗口标题里的展示位（M-02 引入，此前完全无护栏）。
  ['Tauri 配置 version', 'src-tauri/tauri.conf.json', /"version":\s*"([\d.]+)"/],
  ['Tauri 窗口标题版本', 'src-tauri/tauri.conf.json', /"title":\s*"[^"]*?v([\d.]+)"/],
];

const errors = [];

for (const [label, file, re, onlyFirst] of CHECKS) {
  const text = read(file);
  if (text == null) {
    errors.push(`[缺失文件] ${label}：${file}`);
    continue;
  }
  const flags = re.flags.includes('g') ? re.flags : `${re.flags}g`;
  const all = [...text.matchAll(new RegExp(re.source, flags))].map((m) => m[1]);
  const found = new Set(onlyFirst ? all.slice(0, 1) : all);

  if (found.size === 0) {
    errors.push(`[未找到版本号] ${label}（${file}）—— 展示位可能已重命名或删除，请同步本脚本的 CHECKS`);
    continue;
  }
  const wrong = [...found].filter((v) => v !== pubspecVer);
  if (wrong.length > 0) {
    errors.push(`[不一致] ${label}（${file}）：实际 ${[...wrong].join(', ')}，应为 ${pubspecVer}`);
  }
}

if (errors.length > 0) {
  console.error(`版本一致性校验失败（权威源 pubspec.yaml = ${pubspecVer}）：`);
  for (const e of errors) console.error('  - ' + e);
  process.exit(1);
}
console.log(`版本一致性校验通过：${CHECKS.length} 个检查项的全部展示位均为 v${pubspecVer}`);
