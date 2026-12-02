// scripts/check_version_consistency.mjs
// 版本单一来源：Cargo.toml 的 [workspace.package].version。
// 校验各展示位是否与该权威版本一致；任一不一致则退出码 1（供 CI 拦截）。
//
// 为什么是这 10 个展示位（而非历史上更多）？
//   v1.8.193 起项目收敛为「纯 Rust（Iced）+ 极薄 Tauri 残留」架构：Node/前端栈已删除，
//   因此原 Node 相关展示位（package.json / package-lock.json / vite.config.ts / index.html(Vite)）
//   及独立的 src-tauri/tauri.conf.json「UI 宿主」校验已不再适用——它们被合并/移除。
//   当前 10 项 = 5 个根/文档展示位（Cargo.toml / README / CHANGELOG / site/*）
//              + 3 个设计原型展示位（docs/design/prototype/*）
//              + 2 个 tauri 残留展示位（src-tauri/Cargo.toml / tauri.conf.json，仅供遗留一致性）。
//   ⚠️ 新增任何「对外展示版本号」的文件时，必须同步向本文件 `positions` 数组追加一项，
//      否则该处的版本漂移不会被本门禁拦截（见 round61 N-2）。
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
  ['docs/design/prototype/js/app-shell.js', `APP_VERSION = '${VER}'`],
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
