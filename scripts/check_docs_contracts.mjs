#!/usr/bin/env node
// 文档契约门禁（第 84 轮接入，零依赖）
//
// 校验两件事：
//   1. docs/current/openapi.yaml 的 13 条 `/commands/<name>` 路径 ≡
//      crates/sm-app/src/ipc.rs 的 INVOKE_COMMANDS 常量（双向差集为空）。
//   2. docs/current/ 下每份 `.md` 均已在 docs/INDEX.md 与
//      docs/standards/README.md 登记（D-04 的机械化口径）。
//
// 退出码：0 通过；1 契约不一致 / 索引缺登记；2 读取失败。

import { readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';

const ROOT = process.cwd();
const fail = [];
const read = (p) => readFileSync(join(ROOT, p), 'utf8');

// ---- 1. 命令面 ↔ OpenAPI 路径 ----
let ipc, api;
try {
  ipc = read('crates/sm-app/src/ipc.rs');
  api = read('docs/current/openapi.yaml');
} catch (err) {
  console.error(`✗ 读取失败：${err.message}`);
  process.exit(2);
}

const block = ipc.match(/INVOKE_COMMANDS:\s*&\[&str\]\s*=\s*&\[([\s\S]*?)\];/);
if (!block) {
  console.error('✗ 未能在 ipc.rs 中定位 INVOKE_COMMANDS 定义');
  process.exit(2);
}
const commands = [...block[1].matchAll(/"([^"]+)"/g)].map((m) => m[1]);
const paths = [...api.matchAll(/^\s{2}\/commands\/([A-Za-z0-9_]+):/gm)].map((m) => m[1]);

const missingInApi = commands.filter((c) => !paths.includes(c));
const missingInCode = paths.filter((p) => !commands.includes(p));

if (commands.length !== 13) fail.push(`INVOKE_COMMANDS 数量 ${commands.length}（期望 13）`);
if (paths.length !== 13) fail.push(`openapi 路径数量 ${paths.length}（期望 13）`);
if (missingInApi.length) fail.push(`OpenAPI 缺路径：${missingInApi.join(', ')}`);
if (missingInCode.length) fail.push(`代码缺命令：${missingInCode.join(', ')}`);

// ---- 2. L2 文档索引登记 ----
const l2Docs = readdirSync(join(ROOT, 'docs/current'))
  .filter((f) => f.endsWith('.md'))
  .filter((f) => f !== 'README.md')
  .sort();

let index, standards;
try {
  index = read('docs/INDEX.md');
  standards = read('docs/standards/README.md');
} catch (err) {
  console.error(`✗ 读取索引失败：${err.message}`);
  process.exit(2);
}

for (const doc of l2Docs) {
  if (!index.includes(`current/${doc}`)) fail.push(`docs/INDEX.md 未登记 ${doc}`);
  if (!standards.includes(doc)) fail.push(`docs/standards/README.md 未登记 ${doc}`);
}
if (!index.includes('current/openapi.yaml')) fail.push('docs/INDEX.md 未登记 openapi.yaml');

// ---- 输出 ----
console.log(`命令面: ${commands.length} 条；OpenAPI 路径: ${paths.length} 条`);
console.log(`L2 文档: ${l2Docs.length} 份（${l2Docs.join(' / ')}）`);
if (fail.length) {
  console.error('\n✗ 文档契约校验失败：');
  for (const f of fail) console.error(`  - ${f}`);
  process.exit(1);
}
console.log('\n✓ 文档契约校验通过：命令面 ≡ OpenAPI，L2 索引登记完整');
