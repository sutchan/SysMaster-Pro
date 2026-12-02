#!/usr/bin/env node
// 三语词条 parity 门禁（第 84 轮接入，零依赖）
//
// 数据源：crates/sm-ui/src/i18n/table.rs 的 STRINGS 表（每行 key + [zh-CN, zh-TW, en]）。
// 校验：① 三语槽位齐全且均非空；② key 不重复；③ key 命名符合点分小写法。
// 说明：parity 由表结构保证「每行恒 3 语」，本门禁拦截空串、漏译占位与重复键。
//
// 退出码：0 通过；1 违规；2 读取失败。

import { readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';

const FILE = 'crates/sm-ui/src/i18n/table.rs';
const SRC_DIR = 'crates/sm-ui/src';
let src;
try {
  src = readFileSync(join(process.cwd(), FILE), 'utf8');
} catch (err) {
  console.error(`✗ 读取 ${FILE} 失败：${err.message}`);
  process.exit(2);
}

const ROW = /^\s*\("([^"]+)",\s*\[\s*("(?:[^"\\]|\\.)*")\s*,\s*("(?:[^"\\]|\\.)*")\s*,\s*("(?:[^"\\]|\\.)*")\s*\]\s*\),?$/gm;
const rows = [...src.matchAll(ROW)].map((m) => ({
  key: m[1],
  values: [m[2], m[3], m[4]].map((v) => v.slice(1, -1)),
}));

const fail = [];
if (rows.length === 0) fail.push('未解析到任何词条（表结构可能已变更）');

const seen = new Map();
for (const { key, values } of rows) {
  if (seen.has(key)) fail.push(`重复 key：${key}（首见第 ${seen.get(key)} 行）`);
  else seen.set(key, seen.size + 1);
  if (!/^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$/.test(key)) fail.push(`key 命名不合规：${key}`);
  values.forEach((v, i) => {
    if (v.trim() === '') fail.push(`${key} 第 ${i + 1} 语为空`);
    if (v === 'TODO' || v === 'TBD') fail.push(`${key} 第 ${i + 1} 语为占位 ${v}`);
  });
}

console.log(`词条数: ${rows.length}；key 唯一数: ${seen.size}`);

// 缺键检查（PR-30）：代码里 `t("k")` / `tf("k", ...)` 引用的 key 必须在表中存在。
// 只收集字面量 key；`screen.title()` 之类动态取值不在覆盖范围（其 key 由枚举臂锁定）。
const rsFiles = [];
const walk = (dir) => {
  for (const name of readdirSync(dir, { withFileTypes: true })) {
    const full = join(dir, name.name);
    if (name.isDirectory()) walk(full);
    else if (name.name.endsWith('.rs')) rsFiles.push(full);
  }
};
walk(SRC_DIR);

const used = new Set();
for (const file of rsFiles) {
  // 跳过测试代码：缺键回退测试（`t("no.such.key")`）是有意引用不存在的 key。
  // 内联 `#[cfg(test)]` 之后的内容同样截断。
  if (file.endsWith('tests.rs')) continue;
  const text = readFileSync(file, 'utf8').split('#[cfg(test)]')[0];
  for (const m of text.matchAll(/\b(?:t|tf)\(\s*"([^"]+)"/g)) used.add(m[1]);
}
const missing = [...used].filter((k) => !seen.has(k));
for (const k of missing) fail.push(`代码引用未登记词条：${k}`);

if (fail.length) {
  console.error('\n✗ 三语 parity 校验失败：');
  for (const f of fail) console.error(`  - ${f}`);
  process.exit(1);
}
console.log(
  `\n✓ 三语 parity 校验通过：三语齐全、无空串、无重复 key；代码引用 ${used.size} 个 key 全部已登记`,
);
