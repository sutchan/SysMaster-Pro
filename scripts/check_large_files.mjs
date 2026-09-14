// check_large_files.mjs — SysMaster-Pro 单文件行数监控（T-25）
//
// 扫描源码目录，报告超过阈值的超大文件，便于后续按职责拆分（见用户规则：
// 代码文件单文件 >200 行须拆分；本脚本以 300 行作为 CI 预警阈值）。
// 仅警告、不阻断 CI：存量大文件需逐步拆分，避免一次性失败阻塞合入。
//
// 用法：node scripts/check_large_files.mjs
import { readFileSync, readdirSync } from 'node:fs';
import { dirname, resolve, extname } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = resolve(__dirname, '..');

const THRESHOLD = 300;
const SCAN_DIRS = ['lib', 'test', 'scripts', 'windows', 'web'];
const EXCLUDE_PREFIXES = [
  'lib/l10n', // gen-l10n 生成产物
  'windows/runner', // Flutter 生成的 Windows runner 样板，非手写业务代码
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
