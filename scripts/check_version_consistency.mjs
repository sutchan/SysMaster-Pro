// scripts/check_version_consistency.mjs
// CI 兼容入口：校验逻辑在 version-check.mjs，公共读取在 version-shared.mjs；
// 唯一权威源为根 VERSION。
// 退出码：0 一致；1 存在漂移；2 读取 / 配置错误。
import { readVersion, checkAll } from './version-core.mjs';

try {
  const version = readVersion();
  const result = checkAll(process.cwd(), version);
  if (result.problems.length) {
    for (const problem of result.problems) console.error(`✗ ${problem}`);
    console.error(`\n版本一致性: 失败 — ${result.problems.length} 项问题，权威版本 v${version}`);
    process.exit(1);
  }
  console.log(`✓ 版本一致性: 通过 — ${result.checked.length} 个槽位全部为 v${version}`);
} catch (error) {
  console.error(`✗ ${error.message}`);
  process.exit(2);
}
