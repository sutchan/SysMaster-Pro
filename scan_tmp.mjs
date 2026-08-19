import fs from 'fs';
import path from 'path';

const rows = [];
const over200 = [];
let stackTraceHits = [];
let emptyCatch = [];
let mojibake = [];

const SUSPECT = ['閺','鎬','鍣','鐨','瀵','鎸','缂','鐢','鍔','鏄','鎴','浣','鍜','鐜','鏂','鍚','鏋','闂','鍦','鍒','鑺','鏃','鐗','鍏','鎾','鏌','鐠','鎿','闃','鑳','鎯','鐩','鍐','鍗','璀','宸','鸿','嚦','煎','鍙','栨','秷','纭','畾','鍚楋','紵','鍐?'];

function walk(dir) {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const f = path.join(dir, e.name);
    if (e.isDirectory()) walk(f);
    else if (e.name.endsWith('.dart')) {
      const txt = fs.readFileSync(f, 'utf8');
      const lines = txt.split('\n');
      const rel = path.relative('.', f).replace(/\\/g, '/');
      rows.push([lines.length, rel]);
      if (lines.length > 200) over200.push([lines.length, rel]);
      lines.forEach((l, i) => {
        if (/catch\s*\(\s*\w+\s*,\s*stackTrace\s*\)/.test(l)) stackTraceHits.push(`${rel}:${i + 1}`);
        if (/catch\s*\([^)]*\)\s*\{\s*\}/.test(l)) emptyCatch.push(`${rel}:${i + 1}`);
        if (SUSPECT.some((s) => l.includes(s))) mojibake.push(`${rel}:${i + 1}`);
      });
    }
  }
}
walk('lib');

const out = [];
out.push('=== FILES OVER 200 LINES (' + over200.length + ') ===');
over200.sort((a, b) => b[0] - a[0]).forEach(([n, p]) => out.push(n + '  ' + p));
out.push('');
out.push('=== catch(e, stackTrace) OCCURRENCES (' + stackTraceHits.length + ') ===');
out.push(stackTraceHits.join('\n'));
out.push('');
out.push('=== EMPTY CATCH (' + emptyCatch.length + ') ===');
out.push(emptyCatch.join('\n'));
out.push('');
out.push('=== POSSIBLE MOJIBAKE (' + mojibake.length + ') ===');
out.push(mojibake.join('\n'));
out.push('');
out.push('TOTAL dart files: ' + rows.length);

fs.writeFileSync('scan_report.txt', out.join('\n'), 'utf8');
console.log('written');
