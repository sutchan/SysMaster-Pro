// scripts/check_version_consistency.mjs
// 版本单一来源：Cargo.toml 的 [workspace.package].version。
// 校验各展示位是否与该权威版本一致；任一不一致则退出码 1（供 CI 拦截）。
import { readFileSync } from 'node:fs';

function getAuthoritative() {
  const t = readFileSync('Cargo.toml', 'utf8');
  const m = t.match(/\[workspace\.package\][\s\S]*?version = "(\d+\.\d+\.\d+)"/);
  if (!m) {
    // 兜底：取第一个 version 字段
    const m2 = t.match(/version = "(\d+\.\d+\.\d+)"/);
    if (!m2) { console.error('✗ 无法从 Cargo.toml 读取权威版本'); process.exit(2); }
    return m2[1];
  }
  return m[1];
}

const VER = getAuthoritative();

// 展示位：文件 + 该文件内期望出现的版本字面量
const positions = [
  ['Cargo.toml', `version = "${VER}"`],
  ['src-tauri/Cargo.toml', `version = "${VER}"`],
  ['README.md', `v${VER}`],
  ['CHANGELOG.md', `## [${VER}]`],
  ['docs/design/prototype/js/app.js', `APP_VERSION = '${VER}'`],
  ['docs/design/prototype/prototype.html', VER],
  ['docs/design/prototype/wireframes.html', VER],
  ['site/index.html', `v${VER}`],
  ['site/app.js', `APP_VERSION = '${VER}'`],
  ['src-tauri/tauri.conf.json', `"version": "${VER}"`],
];

let ok = true;
const checked = [];
for (const [file, expect] of positions) {
  let t;
  try { t = readFileSync(file, 'utf8'); }
  catch (e) { console.error(`✗ 缺失文件: ${file}`); ok = false; continue; }
  checked.push(file);
  if (t.includes(expect)) {
    console.log(`✓ ${file}`);
  } else {
    console.error(`✗ ${file} 未包含期望版本: ${expect}`);
    ok = false;
  }
}

console.log(`\n版本一致性: ${ok ? '通过' : '失败'} — 已核对 ${checked.length}/${positions.length} 个展示位，权威版本 v${VER}`);
process.exit(ok ? 0 : 1);
