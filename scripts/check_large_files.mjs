// check_large_files.mjs v1.8.162 — SysMaster-Pro 单文件行数监控
//
// 扫描源码目录，报告超过 200 行阈值的文件，对齐项目规则：
// 代码文件单文件 >200 行须按职责拆分（UI / 逻辑 / 常量 / 工具分别成文件）。
// 阈值与规则一致（不再放宽到 300），确保门禁能真实反映规则。
//
// T-24（v1.8.162）：由「仅警告」升级为**阻断**——出现清单外的新增超限文件
// 时 process.exit(1)，CI 失败，防止回归。已存在的存量超限文件放入 ALLOWLIST
// 作为已知技术债跟踪（对应 tasks.md 的 S2~S5 与 service 包装器拆分），
// 待逐步拆分后从清单移除。
//
// 排除范围：
// - windows/：原生 C++（MSVC 工具链），独立于 Dart 拆分规则；
// - prototype/：静态原型稿，不参与构建；
// - 生成的 Flutter runner / 注册样板。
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
  'windows', // 原生 C++（MSVC），独立于 Dart 拆分规则；含 runner / generated 样板
];
const EXTS = new Set([
  '.dart', '.ts', '.tsx', '.js', '.jsx', '.cpp', '.h', '.py', '.go', '.java',
]);

// 已知存量超限文件（技术债，对应 tasks.md 的 S2~S5 与 service 包装器拆分）。
// 拆分完成一项即从本清单移除一项，使门禁逐步收紧。
const ALLOWLIST = new Set([
  // S2~S5：屏幕级组件拆分 backlog
  'lib/screens/process_screen.dart',
  'lib/screens/dashboard_screen.dart',
  'lib/screens/cleaner_screen.dart',
  'lib/screens/optimizer_screen.dart',
  'lib/screens/startup_screen.dart',
  'lib/screens/network_screen.dart',
  'lib/screens/about_screen.dart',
  'lib/screens/logs_screen.dart',
  // service 平台包装器：Windows API 互操作，固有较长，待抽常量/纯解析器
  'lib/services/hardware_service_io.dart',
  'lib/services/process_service_io.dart',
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
  const rel = f.slice(root.length + 1).replace(/\\/g, '/');
  if (ALLOWLIST.has(rel)) continue; // 已知存量债，放行
  const n = readFileSync(f, 'utf8').split('\n').length;
  if (n > THRESHOLD) {
    violations.push([rel, n]);
  }
}
violations.sort((a, b) => b[1] - a[1]);

if (violations.length) {
  console.error(`大文件监控（阈值 ${THRESHOLD} 行）：发现 ${violations.length} 个新增超限文件（清单外）`);
  for (const [p, n] of violations) console.error(`  - ${p}: ${n} 行`);
  console.error('阻断 CI：请按职责拆分为更小的模块（UI/逻辑/常量/工具分别成文件）。');
  process.exit(1); // T-24：阻断
}
console.log(`大文件监控通过：无新增超限文件（扫描 ${files.length} 个源文件，已知债 ${ALLOWLIST.size} 个）`);
