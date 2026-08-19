// 通用：按文件应用给定高置信替换（参数：文件路径，替换对文件）
import fs from 'fs';
const f = process.argv[2];
const dictFile = process.argv[3];
if (!f || !dictFile) { console.error('usage: node repair_file.mjs <md> <dict.mjs>'); process.exit(1); }
const dict = (await import('file:///' + dictFile.replace(/\\/g, '/'))).default;
let s = fs.readFileSync(f, 'utf8');
let n = 0;
for (const [o, nw] of dict) {
  if (s.includes(o)) { s = s.split(o).join(nw); n++; }
}
fs.writeFileSync(f, s);
const left = (fs.readFileSync(f, 'utf8').match(/\uFFFD/g) || []).length;
console.log('applied', n, 'fixes; remaining FFFD:', left);
