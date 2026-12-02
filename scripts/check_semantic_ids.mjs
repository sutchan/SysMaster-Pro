#!/usr/bin/env node
// scripts/check_semantic_ids.mjs — 语义化标识门禁
//
// 校验三件事，防止调试定位锚点随迭代漂移：
//   1. 原型 `prototype.html` 的 HTML id 全局唯一；
//   2. 每个 `.nav-item[data-screen]` 都能找到 `section#screen-<name>`，
//      且 section 的 `data-testid` 与 id 同名（`screen:<name>`）；
//   3. Rust 侧 `Screen::id()` 覆盖全部 10 个屏位且取值唯一，
//      并且根视图存在 `screen-root:<id>` 包装。
//
// 零依赖：仅用 node 内置 fs / path / url。退出码：0 通过，1 阻断。

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "..");
const PROTO = path.join(ROOT, "docs", "design", "prototype", "prototype.html");
const SITE = path.join(ROOT, "site", "index.html");
const SCREEN_RS = path.join(ROOT, "crates", "sm-ui", "src", "screen.rs");
const APP_RS = path.join(ROOT, "crates", "sm-ui", "src", "app.rs");

const problems = [];

const html = fs.readFileSync(PROTO, "utf8");

// 1. id 唯一性（原型 + 介绍页）
for (const [label, file] of [
  ["prototype.html", PROTO],
  ["site/index.html", SITE],
]) {
  const text = fs.readFileSync(file, "utf8");
  const ids = [...text.matchAll(/\sid="([^"]+)"/g)].map((m) => m[1]);
  const seen = new Map();
  for (const id of ids) seen.set(id, (seen.get(id) ?? 0) + 1);
  for (const [id, n] of seen) {
    if (n > 1) problems.push(`${label}: id 重复 ${id} ×${n}`);
  }
}

// 2. 导航 → 屏 section 对应
const protoIds = [...html.matchAll(/\sid="([^"]+)"/g)].map((m) => m[1]);
const navs = [...html.matchAll(/class="nav-item[^"]*"[^>]*data-screen="([^"]+)"/g)].map(
  (m) => m[1],
);
const sections = new Map();
for (const m of html.matchAll(/<section\s+id="screen-([^"]+)"[^>]*data-testid="([^"]+)"/g)) {
  sections.set(m[1], m[2]);
}
for (const name of navs) {
  if (!sections.has(name)) {
    problems.push(`prototype.html: 导航 data-screen="${name}" 缺少 section#screen-${name}`);
  } else if (sections.get(name) !== `screen:${name}`) {
    problems.push(
      `prototype.html: section#screen-${name} 的 data-testid 应为 "screen:${name}"，实为 "${sections.get(name)}"`,
    );
  }
}

// 3. Rust 屏位 id 覆盖与唯一
const screenRs = fs.readFileSync(SCREEN_RS, "utf8");
// 只取 `pub fn id()` 到 `pub fn is_expert()` 之间，避免把 `title()` 的 i18n key 误当 id。
const idBlock = screenRs.slice(
  screenRs.indexOf("pub fn id("),
  screenRs.indexOf("pub fn is_expert("),
);
const armIds = [...idBlock.matchAll(/Screen::(\w+)\s*=>\s*"([^"]+)"/g)].map((m) => m[1]);
const armPairs = [...idBlock.matchAll(/Screen::(\w+)\s*=>\s*"([^"]+)"/g)].map((m) => ({
  variant: m[1],
  id: m[2],
}));
if (armIds.length !== 10) problems.push(`screen.rs: Screen::id() 分支 ${armIds.length} 个，应为 10`);
const dup = armIds.filter((v, i) => armIds.indexOf(v) !== i);
if (dup.length) problems.push(`screen.rs: 重复屏位 id: ${dup.join(", ")}`);

// 3b. 每个屏位必须有屏内容器 `screen:<id>`；且 10 屏都能从侧栏导航到达。
// 逐文件收集 sm-ui 源码，避免 `screen.rs` 自身的 id 字符串被误当成容器。
const uiSrcDir = path.join(ROOT, "crates", "sm-ui", "src");
const uiFiles = [];
const walk = (dir) => {
  for (const name of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, name.name);
    if (name.isDirectory()) walk(full);
    else if (name.name.endsWith(".rs")) uiFiles.push(full);
  }
};
walk(uiSrcDir);
const screenViews = uiFiles
  .filter((f) => !f.endsWith("screen.rs"))
  .map((f) => fs.readFileSync(f, "utf8"))
  .join("\n");
const navRs = fs.readFileSync(path.join(uiSrcDir, "nav.rs"), "utf8");
for (const { variant, id } of armPairs) {
  if (!screenViews.includes(`screen:${id}`)) {
    problems.push(`sm-ui: 屏位 ${id} 缺少容器 id "screen:${id}"`);
  }
  if (!/format!\(\s*"nav:/.test(navRs) || !navRs.includes(`Screen::${variant}`)) {
    problems.push(`nav.rs: 屏位 ${id} 未出现在侧栏导航（nav:<id> 标识缺失）`);
  }
}
if (!/format!\(\s*"nav:/.test(navRs)) {
  problems.push('nav.rs: 缺少 nav:<id> Tooltip 稳定标识');
}

const appRs = fs.readFileSync(APP_RS, "utf8");
if (!appRs.includes('"screen-root:{}"')) {
  problems.push("app.rs: 缺少 screen-root:<id> 语义根容器");
}

if (problems.length) {
  console.error("✗ 语义化标识校验失败：");
  for (const p of problems) console.error(`  - ${p}`);
  process.exit(1);
}
console.log(
  `✓ 语义化标识校验通过：原型 id ${protoIds.length} 个唯一；站点 id 唯一；导航 ${navs.length} 项均有对应 section；Rust 屏位 ${armIds.length} 个唯一`,
);
