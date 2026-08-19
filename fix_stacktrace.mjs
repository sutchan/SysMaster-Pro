// 安全移除未使用的 catch 绑定变量 stackTrace。
// 策略：定位 `catch (x, stackTrace) {` 后，用括号计数找到该 catch 块的精确范围，
// 仅当块内没有任何 `stackTrace` 标识符引用时，才把绑定改写为 `catch (x)`。
import fs from 'fs';
import path from 'path';

const RE = /catch\s*\(\s*([A-Za-z_]\w*)\s*,\s*stackTrace\s*\)\s*\{/g;
let changedFiles = 0;
let changedSites = 0;
const skipped = [];

function findBlockEnd(text, openBraceIdx) {
  let depth = 0;
  for (let i = openBraceIdx; i < text.length; i++) {
    const ch = text[i];
    if (ch === '{') depth++;
    else if (ch === '}') {
      depth--;
      if (depth === 0) return i;
    }
  }
  return -1;
}

function processFile(file) {
  let text = fs.readFileSync(file, 'utf8');
  const rel = path.relative('.', file).replace(/\\/g, '/');
  let result = text;
  let fileChanged = false;

  // 反向遍历，避免替换后偏移影响后续匹配位置
  const matches = [...text.matchAll(RE)].reverse();
  for (const m of matches) {
    const start = m.index;
    const openBrace = start + m[0].length - 1;
    const end = findBlockEnd(text, openBrace);
    if (end === -1) continue;
    const body = text.slice(openBrace + 1, end);
    if (/\bstackTrace\b/.test(body)) {
      skipped.push(`${rel} (stackTrace 实际被使用，保留)`);
      continue;
    }
    const replacement = `catch (${m[1]}) {`;
    result = result.slice(0, start) + replacement + result.slice(openBrace + 1);
    fileChanged = true;
    changedSites++;
  }

  if (fileChanged) {
    fs.writeFileSync(file, result, 'utf8');
    changedFiles++;
  }
}

function walk(dir) {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const f = path.join(dir, e.name);
    if (e.isDirectory()) walk(f);
    else if (e.name.endsWith('.dart')) processFile(f);
  }
}
walk('lib');

const lines = [
  `changed files: ${changedFiles}`,
  `changed sites: ${changedSites}`,
  `skipped (stackTrace used): ${skipped.length}`,
  ...skipped,
];
fs.writeFileSync('stacktrace_report.txt', lines.join('\n'), 'utf8');
console.log('done');
