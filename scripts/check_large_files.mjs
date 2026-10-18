// check_large_files.mjs v1.8.179 — SysMaster-Pro 单文件行数监控
//
// 扫描源码目录，报告超过 200 行阈值的文件，对齐项目规则：
// 代码文件单文件 >200 行须按职责拆分（UI / 逻辑 / 常量 / 工具分别成文件）。
// 阈值与规则一致，确保门禁能真实反映规则。
//
// T-24（v1.8.162）：由「仅警告」升级为**阻断**——出现清单外的新增超限文件
// 时 process.exit(1)，CI 失败，防止回归。已存在的存量超限文件放入 ALLOWLIST
// 作为已知技术债跟踪（对应 tasks.md 的 S2~S5 与 service 包装器拆分），
// 待逐步拆分后从清单移除。
//
// ⚠️ v1.8.178（第 22 轮审查 G-1「门禁覆盖缺口」第 10 次实证）：本脚本此前
// **只扫 `src`/`scripts`/`server`**，而 `server/` 已在 628056c3 删除（死引用），
// `crates/`（4303 行 Rust）与 `src-tauri/`（宿主）**完全不在扫描范围**。
// 后果：EXTS 里写了 `.rs` 却无任何 Rust 目录可扫 ⇒ 「Rust 纳入 200 行门禁」
// 只是一句注释，`startup.rs` 443 行等 6 个 Rust 超限文件长期零告警。
// 现补入两个目录；`server` 已删除故移除（保留空项会让 walk 静默 no-op，掩盖误配）。
//
// 排除范围：
// - docs/design/prototype/：已归档静态原型稿，不参与构建（不在 SCAN_DIRS 内）。
//
// 用法：node scripts/check_large_files.mjs
import { readFileSync, readdirSync } from 'node:fs';
import { dirname, resolve, extname } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = resolve(__dirname, '..');

const THRESHOLD = 200;
// Flutter 栈（lib/ test/ windows/ web/）已在 M-24 移除，server/ 已删（628056c3）。
// 现存源码目录 = 前端 src/ + 门禁 scripts/ + Rust crates/ + Tauri 宿主 src-tauri/。
const SCAN_DIRS = ['src', 'scripts', 'crates', 'src-tauri'];
const EXCLUDE_PREFIXES = [];
// 构建产物/依赖/版本控制目录一律跳过：cargo 的 `target/`（含 tauri 代码生成的
// web_atoms named_entities.rs / generated.rs 等上万行自动生成代码）若被扫描，
// 会误报超限并阻断 CI；node_modules/.git 同理。v1.8.179 补（实跑发现漏排除）。
const EXCLUDE_DIR_NAMES = new Set(['target', 'node_modules', '.git']);
const EXTS = new Set([
  '.ts', '.tsx', '.js', '.jsx', '.cpp', '.h', '.py', '.go', '.java', '.rs',
]);

// 已知存量超限文件（技术债）。拆分完成一项即从本清单移除一项，使门禁逐步收紧。
const ALLOWLIST = new Set([
  // src/stores/system.ts：Zustand store 编排（含多 slice/action），现 218 行；
  // 待按 slice 拆为子模块（types/constants/纯逻辑）后从清单移除（遵循 200 行拆分规则）。
  'src/stores/system.ts',
  // ---- 以下为 v1.8.178 首次纳入 Rust 扫描后暴露的存量超限（技术债，非新增） ----
  // M-08 自启项四源枚举（注册表 + 启动文件夹 + 服务 + toggle 写回）职责过宽，
  // 待拆为 registry.rs / folder.rs / service.rs（2026-10-18 记录，尚未拆分）。
  'crates/sm-sys/src/startup.rs',
  // M-06~M-13 共用数据契约集中于单文件；待按域拆为 metric/process/hardware 等分片。
  'crates/sm-core/src/models.rs',
  // M-06 原生指标采集（CPU/内存/磁盘/网络 + ping 解析）待按采样源拆分。
  'crates/sm-sys/src/metrics.rs',
  // M-13 硬件透视采集；待按来源拆分。
  'crates/sm-sys/src/hardware.rs',
  // M-14 维护执行器含 5 个单测；待把测试模块移入 tests/ 目录。
  'crates/sm-core/src/maintenance/mod.rs',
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
      if (EXCLUDE_DIR_NAMES.has(e.name)) continue;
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
