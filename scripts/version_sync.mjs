// scripts/version_sync.mjs
// 用法：
//   node scripts/version_sync.mjs                 从 VERSION 同步全部消费者
//   node scripts/version_sync.mjs --check         只校验，不一致退出 1（CI 门禁）
//   node scripts/version_sync.mjs --set X.Y.Z     设定新版本并同步（只允许升版）
//   node scripts/version_sync.mjs --dry-run       只展示将要修改的文件
import {
  VERSION_FILE,
  readVersion,
  validateVersion,
  checkAll,
  syncAll,
  writeChanges,
  writeVersion,
} from './version-core.mjs';

const args = process.argv.slice(2);
const check = args.includes('--check');
const dryRun = args.includes('--dry-run');
const setIndex = args.indexOf('--set');
const next = setIndex >= 0 ? args[setIndex + 1] : undefined;

function runCheck() {
  const version = readVersion();
  const result = checkAll(process.cwd(), version);
  if (result.problems.length) {
    for (const problem of result.problems) console.error(`✗ ${problem}`);
    console.error(`\n版本一致性: 失败 — ${result.problems.length} 项问题，权威版本 v${version}`);
    process.exit(1);
  }
  console.log(`✓ 版本一致性: 通过 — ${result.checked.length} 个槽位全部为 v${version}`);
}

function compareVersions(a, b) {
  const pa = a.split('.').map(Number);
  const pb = b.split('.').map(Number);
  for (let i = 0; i < 3; i += 1) {
    if (pa[i] !== pb[i]) return pa[i] - pb[i];
  }
  return 0;
}

function runSet() {
  if (!next) throw new Error('--set 需要版本号，例如 --set 1.8.226');
  validateVersion(next, '--set 版本号');
  const current = readVersion();
  if (compareVersions(next, current) < 0) {
    throw new Error(`拒绝降版：${current} → ${next}；回滚请用 git revert`);
  }
  if (next === current) console.log(`版本已是 ${current}，仅执行槽位同步`);
  const changes = syncAll(process.cwd(), next);
  writeChanges(process.cwd(), changes, dryRun);
  if (!dryRun && next !== current) writeVersion(process.cwd(), next);
  console.log(`${dryRun ? '将' : '已'}同步 ${changes.length} 个文件；${VERSION_FILE} = ${next}`);
  if (changes.length) console.log(changes.map((change) => `  - ${change.file}`).join('\n'));
  console.log('下一步：在 CHANGELOG.md 写 ## [' + next + '] 小节，再运行 --check');
}

function runSync() {
  const current = readVersion();
  const changes = syncAll(process.cwd(), current);
  writeChanges(process.cwd(), changes, dryRun);
  console.log(`${dryRun ? '将' : '已'}同步 ${changes.length} 个漂移槽位为 v${current}`);
  if (changes.length) console.log(changes.map((change) => `  - ${change.file}`).join('\n'));
}

try {
  if (check) runCheck();
  else if (setIndex >= 0) runSet();
  else runSync();
} catch (error) {
  console.error(`✗ ${error.message}`);
  process.exit(2);
}
