#!/usr/bin/env node
// scripts/check_large_files.mjs — 大文件门禁（T-24 / 200 行拆分规范）
//
// 规则：应用源码文件超过 200 行即视为「需按职责拆分」，CI 阻断。
// 背景：v1.8.197 起 `crates/sm-sys/src/cleanup.rs`(209 行) 拆为
//   cleanup.rs + cleanup/junk.rs + cleanup/trim.rs，确立 200 行硬上限；
//   该脚本最初随 `scripts/` 清理被误删（v1.8.194 前后），本文件为等价重建，
//   专用于拦截 Rust 应用源码回归超长。
//
// 扫描范围（应用源码）：
//   - crates/            （Rust 业务内核 / 系统交互 / 提权 / 用例门面 / UI）
//   - src-tauri/src/     （Tauri 宿主源码，排除生成目录）
//   - src/               （前端源码，当前为空目录，保留以兼容未来 React/TS）
// 文件类型：.rs / .ts / .tsx / .js（应用源码；.html/.css/.md 等非源码不计）
//
// 例外（零依赖静态落地页，standards/README §3 明示豁免）：
//   - site/app.js        （~308 行，单一自包含脚本，拆 ES Module 会破坏 file:// 预览）
//   - site/index.html    （~301 行，同上）
//
// 不扫描：node_modules / target / .git / gen / .tauri 等生成/依赖目录。
//
// 退出码：发现超长文件 → 1（CI 阻断）；否则 0。

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "..");

const MAX_LINES = 200;

const SCAN_ROOTS = ["crates", path.join("src-tauri", "src"), "src"];
const EXTENSIONS = new Set([".rs", ".ts", ".tsx", ".js"]);

const EXEMPT_REL = new Set([
  path.join("site", "app.js"),
  path.join("site", "index.html"),
]);

const SKIP_DIRS = new Set([
  "node_modules",
  "target",
  ".git",
  "gen",
  ".tauri",
  "dist",
  "build",
]);

function walk(dir, out) {
  let entries;
  try {
    entries = fs.readdirSync(dir, { withFileTypes: true });
  } catch {
    return;
  }
  for (const e of entries) {
    const full = path.join(dir, e.name);
    if (e.isDirectory()) {
      if (SKIP_DIRS.has(e.name)) continue;
      walk(full, out);
    } else if (e.isFile()) {
      const ext = path.extname(e.name).toLowerCase();
      if (!EXTENSIONS.has(ext)) continue;
      const rel = path.relative(ROOT, full).split(path.sep).join("/");
      if (EXEMPT_REL.has(rel)) continue;
      out.push(full);
    }
  }
}

function countLines(full) {
  const buf = fs.readFileSync(full);
  if (buf.length === 0) return 0;
  let n = 0;
  for (let i = 0; i < buf.length; i++) {
    if (buf[i] === 0x0a) n++;
  }
  // 末尾若无换行符，最后一行也算一行。
  if (buf[buf.length - 1] !== 0x0a) n++;
  return n;
}

const files = [];
for (const r of SCAN_ROOTS) {
  const abs = path.join(ROOT, r);
  if (fs.existsSync(abs)) walk(abs, files);
}

const violations = [];
for (const f of files) {
  const lines = countLines(f);
  if (lines > MAX_LINES) {
    violations.push({ rel: path.relative(ROOT, f), lines });
  }
}

violations.sort((a, b) => b.lines - a.lines);

console.log(`大文件门禁（阈值 ${MAX_LINES} 行）：扫描 ${files.length} 个源码文件`);
if (violations.length === 0) {
  console.log("✓ 无超长文件，门禁通过。");
  process.exit(0);
}

console.log(`✗ 发现 ${violations.length} 个超过 ${MAX_LINES} 行的文件，需按职责拆分：`);
for (const v of violations) {
  console.log(`  - ${v.rel} (${v.lines} 行)`);
}
console.log("\n建议：将超长文件按职责拆分为多个模块（参考 crates/sm-sys/src/cleanup 拆分先例）。");
process.exit(1);
