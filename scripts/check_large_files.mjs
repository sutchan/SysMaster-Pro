// check_large_files.mjs v1.8.148 — SysMaster-Pro 单文件行数监控
//
// 扫描源码目录，报告超过 200 行阈值的文件，对齐项目规则：
// 代码文件单文件 >200 行须按职责拆分（UI / 逻辑 / 常量 / 工具分别成文件）。
// 阈值与规则一致（不再放宽到 300），确保门禁能真实反映规则。
// 仅警告、不阻断 CI：存量超限文件需逐步拆分，避免一次性失败阻塞合入。
//
// 不扫描 prototype/：该目录是静态原型稿（HTML/CSS/JS），不参与构建，
// 拆分对可维护性无实质收益；其超长主文件已在 docs/standards/directory-structure.md 记录。
//
// 用法：node scripts/check_large_files.mjs
import { readFileSync, readdirSync } from 'node:fs';
import { dirname, resolve, extname } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = resolve(__dirname, '..');

const THRESHOLD = 200;
const SCAN_DIRS = ['lib', 'test', 'scripts', 'server', 'windows', 'web'];
const EXCLUDE_PREFIXES = [
  'windows/runner', // Flutter 生成的 Windows runner 样板，非手写业务代码
  'windows/flutter/generated_plugin_registrant.h', // 构建期由 flutter pub get 生成
  'windows/flutter/generated_plugin_registrant.cc',
];
const EXTS = new Set([
  '.dart', '.ts', '.tsx', '.js', '.jsx', '.cpp', '.h', '.py', '.go', '.java',
]);

function walk(dir, out) {
  let entries;
  try {
    entries = readdirSync(dir, { withFileTypes: true });
  } catch {
    return;
  }
  for (const e of entries) {
    const full = resolve(dir, e.name);
    const rel = full.slice(root.length + 1).replace(/\\/g, '/');
    if (EXCLUDE_PREFIXES.some((x) => rel === x || rel.startsWith(x + '/'))) continue;
    if (e.isDirectory()) {
      walk(full, out);
    } else if (EXTS.has(extname(e.name))) {
      out.push(full);
    }
  }
}

const files = [];
for (const d of SCAN_DIRS) walk(resolve(root, d), files);

const violations = [];
for (const f of files) {
  const n = readFileSync(f, 'utf8').split('\n').length;
  if (n > THRESHOLD) {
    violations.push([f.slice(root.length + 1).replace(/\\/g, '/'), n]);
  }
}
violations.sort((a, b) => b[1] - a[1]);

if (violations.length) {
  console.warn(`大文件监控（阈值 ${THRESHOLD} 行）：发现 ${violations.length} 个超限文件`);
  for (const [p, n] of violations) console.warn(`  - ${p}: ${n} 行`);
  console.warn('建议：按职责拆分为更小的模块（UI/逻辑/常量/工具分别成文件）。');
  process.exit(0); // 仅警告，不阻断 CI
}
console.log(`大文件监控通过：无文件超过 ${THRESHOLD} 行（扫描 ${files.length} 个源文件）`);
