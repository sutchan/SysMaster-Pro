#!/usr/bin/env node
// 从 CHANGELOG.md 抽取指定版本的发布说明，供 GitHub Release 使用。
//
// 运行：
//   node scripts/extract_release_notes.mjs <version> [--output <file>]
//
// 行为：
//   1. 定位 `## [<version>]` 小节，截取到下一个 `## [` 之前；
//   2. 找不到该版本 → 生成降级说明（含显著警告）并以退出码 0 结束，避免阻断发布流水线；
//   3. 未指定 --output 时输出到 stdout。
//
// 退出码：0 = 成功（含降级）；1 = 参数错误或 CHANGELOG.md 不可读。
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { resolve, dirname } from 'node:path';

const args = process.argv.slice(2);
if (args.length === 0 || args[0] === '-h' || args[0] === '--help') {
  console.error('用法: node scripts/extract_release_notes.mjs <version> [--output <file>]');
  process.exit(1);
}

const version = args[0];
let outputPath = null;
for (let i = 1; i < args.length; i += 1) {
  if (args[i] === '--output') {
    outputPath = args[i + 1];
    i += 1;
  } else {
    console.error(`未知参数: ${args[i]}`);
    process.exit(1);
  }
}

const changelogPath = resolve(process.cwd(), 'CHANGELOG.md');
let changelog;
try {
  changelog = readFileSync(changelogPath, 'utf8');
} catch (err) {
  console.error(`无法读取 ${changelogPath}: ${err.message}`);
  process.exit(1);
}

const lines = changelog.split(/\r?\n/);
// 转义正则元字符，避免版本号含 `+`/`.` 时误匹配
const escaped = version.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
const headingRe = new RegExp(`^##\\s+\\[${escaped}\\](?:\\s*-\\s*(.*))?\\s*$`);
const anyHeadingRe = /^##\s+\[/;

let start = -1;
for (let i = 0; i < lines.length; i += 1) {
  if (headingRe.test(lines[i])) {
    start = i;
    break;
  }
}

let notes;
if (start === -1) {
  notes = [
    `> ⚠️ CHANGELOG.md 中未找到 \`## [${version}]\` 小节，本说明由流水线自动生成。`,
    '',
    `SysMaster-Pro v${version}（Windows x64）。`,
    '',
    '请在 CHANGELOG.md 中补写该版本的变更记录。',
  ].join('\n');
} else {
  const body = [];
  for (let i = start + 1; i < lines.length; i += 1) {
    if (anyHeadingRe.test(lines[i])) break;
    body.push(lines[i]);
  }
  notes = body.join('\n').trim();
  if (notes.length === 0) {
    notes = `SysMaster-Pro v${version}（Windows x64）。CHANGELOG 小节为空，请补写变更记录。`;
  }
}

if (outputPath) {
  const target = resolve(process.cwd(), outputPath);
  mkdirSync(dirname(target), { recursive: true });
  writeFileSync(target, `${notes}\n`, 'utf8');
  console.log(`已写入 ${outputPath}（${notes.length} 字符）`);
} else {
  console.log(notes);
}
