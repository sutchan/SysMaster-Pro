// .tmp-bump-164.mjs v1.8.164 — 一次性版本 bump：1.8.163 → 1.8.164（用完即删）
import { readFileSync, writeFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const FROM = '1.8.163';
const TO = '1.8.164';

const rd = (p) => readFileSync(resolve(root, p), 'utf8');
const wr = (p, s) => writeFileSync(resolve(root, p), s);

// ① 全局展示位：精确串替换 FROM→TO（不碰其他版本号；CHANGELOG 排除，单独 prepend）
const display = [
  'pubspec.yaml',
  'package.json',
  'package-lock.json',
  'README.md',
  'lib/screens/about_screen.dart',
  'lib/ui/main_shell_layout.dart',
  'prototype/js/app.js',
  'prototype/prototype.html',
  'prototype/wireframes.html',
  'site/index.html',
  'site/app.js',
];
for (const f of display) {
  const before = rd(f);
  if (!before.includes(FROM)) {
    console.log(`[SKIP] ${f} 无 ${FROM}`);
    continue;
  }
  const after = before.split(FROM).join(TO);
  wr(f, after);
  console.log(`[OK] ${f}`);
}

// ② 被改动文件的头注释：把首行 `// path: ... vX.Y.Z` 的版本统一为 TO
const headers = [
  'lib/controllers/app_controller.dart',
  'lib/controllers/app_controller_data.dart',
  'lib/controllers/app_controller_handlers.dart',
  'lib/screens/startup_screen.dart',
  'lib/screens/cleaner_screen.dart',
  'lib/ui/main_shell_screens.dart',
];
for (const f of headers) {
  const before = rd(f);
  const after = before.replace(
    /(^\/\/ path: .* v)\d+\.\d+\.\d+/m,
    `$1${TO}`,
  );
  if (after !== before) {
    wr(f, after);
    console.log(`[HDR] ${f}`);
  } else {
    console.log(`[HDR-SKIP] ${f} 头注释未匹配`);
  }
}

// ③ CHANGELOG：顶部新增 [1.8.164] 小节（不改写历史）
const section = `## [${TO}] - 2026-10-14

### 功能 (feat)
- **T-21 收尾：启动项与大文件接入本机真实采集**（\`lib/services/startup_service.dart\` / \`lib/services/large_file_service.dart\`，沿用 \`process_service\` 的 \`_io\`/\`_web\` 双实现范式）：启动项页此前展示 \`seed_data.dart\` 的 6 条种子数据且断言「发布者 Valve Corp / 路径 Steam.exe / +2.8s 开机延迟」等与本机无关的具体事实，大文件页同理渲染示例路径与精确容量。现改为真实枚举注册表 Run/RunOnce（HKCU/HKLM + Wow6432Node）、启动文件夹、计划任务（Logon 触发）、系统服务（Automatic）与系统盘 >1GB 文件（限量前 200）；\`startupListOk\`/\`largeFileListOk\` + 中文结论如实区分「未采集」与「已采集」，空列表不伪装成「本机无自启项/无大文件」。⚠️ 经 \`read_lints\` 静态校验 0 诊断；PowerShell 采集与大文件遍历**未经真机运行验证**，首次真机需复核
- **T-16 收尾：垃圾清理接入真实回收站软删除**（\`lib/services/junk_clean_service.dart\`，落实 T-20 软删决策）：旧实现只把内存态 \`isCleaned\` 置 true、从不调用任何删除 API，却弹「正在清理 / 已释放空间」——把「界面上消失」谎报成「磁盘已腾出」。现改为 Shell.Application 回收站命名空间 \`MoveHere\`，先算体积再移动、按真实释放量累加 \`cumulativeDiskCleanedGB\`，失败保留条目并如实上报；仅针对系统 Temp / 浏览器缓存 / Windows Update 下载目录等白名单目录，不触碰用户文档。⚠️ \`MoveHere\` 的 COM 行为**未经真机验证**

### chore
- 版本一致性门禁同步至 v${TO}（13 个检查项）
`;
{
  const before = rd('CHANGELOG.md');
  const anchor = `## [${FROM}] - 2026-10-13`;
  if (before.includes(anchor)) {
    const after = before.replace(anchor, `${section}\n${anchor}`);
    wr('CHANGELOG.md', after);
    console.log('[CHANGELOG] 已新增 1.8.164 小节');
  } else {
    console.log('[CHANGELOG-SKIP] 未找到 1.8.163 锚点');
  }
}
console.log('done');
