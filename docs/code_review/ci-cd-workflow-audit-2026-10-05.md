# CI/CD 工作流审查报告

> 审查日期：2026-10-05 | 审查基线：pubspec 版本 `1.8.154`
> 审查范围：`.github/workflows/{build,release,pages}.yml`、`scripts/*.mjs`、`.gitignore`、`.github/CODEOWNERS`、`docs/build/ci-cd.md`
> 方法：逐文件通读 + 实跑门禁脚本（`check_version_consistency.mjs` / `check_large_files.mjs`）+ `git log` 追溯

## 结论速览

流水线骨架健康（触发/并发/权限/版本强校验设计到位），**主要风险不在配置本身，而在「文档与实现漂移」和「一个幽灵门禁（重名护栏）」**：
`docs/`、`.gitignore` 注释、乃至长期记忆都在引用一个**仓库中并不存在**的 `check_duplicate_types.dart`；
`docs/build/ci-cd.md` 已落后 16 个版本（v1.8.138 → v1.8.154），多处关键描述与实际工作流相反。

## 1. 现状核对表

| 项 | 文档/记忆声称 | 代码实际 | 判定 |
|---|---|---|---|
| 版本真源覆盖 | "5 处展示位" | `checks` 13 项（README×2、CHANGELOG 顶部、about_screen、main.dart、prototype×3、site×3、package.json、package-lock） | ❌ 文档落后 |
| 大文件阈值 | "300 行预警"（另一处又写 200） | `THRESHOLD = 200`，`process.exit(0)` 恒成功 | ❌ 文档矛盾 + 门禁恒绿 |
| `flutter gen-l10n` | build.yml 首步前置；`flutter gen-l10n` 步骤 | `build.yml` 无此步骤（pubspec 无 `generate:`、无 `l10n.yaml`） | ❌ 文档落后 |
| 跨文件重名护栏 | build.yml `continue-on-error: true` 步骤 + `scripts/check_duplicate_types.dart` + `lib/utils/duplicate_type_scanner.dart` | 三个路径**均不存在**（`git ls-files` 无；`git log --diff-filter=D` 显示 `c469e64` 删除） | ❌ 幽灵门禁 |
| Pages 主通道 | 腾讯云 EdgeOne Pages 为主 | `pages.yml` 已存在且 `site/DEPLOY.md` 将 GitHub Actions 称为主线 | ❌ 需确认主次 |
| 工作流触发 | push `main`/`develop` | push `main`；PR → `main`/`dev`（远程无 `develop` 分支） | ⚠️ 措辞歧义（推 dev 不触发构建，仅 PR 触发） |
| `.gitignore` 吞脚本 | 曾发生 | 已修：移除 `scripts/` 忽略 + `!scripts/*.mjs`；`git ls-files scripts/` 5 个脚本全入库 | ✅ |
| 版本一致性实跑 | — | 通过，13 项全部 = v1.8.154 | ✅ |
| 大文件实跑 | — | 10 个文件超限（仅警告，`lib/main.dart` 719 行、`process_screen.dart` 411 行…） | ⚠️ |

## 2. 值得保留的设计（不要改）

1. **三条流水线职责单一**：`build`（CI 验证）/ `release`（tag → zip+SHA256 → GitHub Release）/ `pages`（静态落地页），互不复用，release 自带完整门禁（因为 tag 推送不触发 build.yml）。
2. **并发分组用提交 SHA**（build.yml）而非 ref：`push` 的 ref 与 PR 的 `refs/pull/n/merge` 恒不同，用 SHA 才能真正去重；`cancel-in-progress: false` 用于 release（避免半份产物）。
3. **release 版本强校验**：tag 经 `env` 传入而非 `${{ }}` 内插（表达式先于脚本求值，内插会被 PowerShell 当代码执行），正则锚定 `$` 防 `v1.2.3; cmd` 尾部载荷；产物自检 `exe 存在` + `zip ≥ 1MB`。
4. **门禁顺序**：秒级 Node 脚本 → `analyze` → `test` → `build`，快速失败省 Windows runner 时长。
5. **权限最小化**：build `contents: read`；pages 仅 `pages: write` + `id-token: write`；CODEOWNERS 把 `.github/workflows/`、`scripts/`、`package*.json`、CMakeLists 锁给 `@sutchan`。
6. **版本一致性收集"全部"匹配而非首个**：历史上 prototype 与落地页脱节 70+ 版门禁没抓到，这个"全量比对"设计是对的。
7. **多通道冗余**：EdgeOne Pages（主）+ GitHub Pages（备），任一挂掉仍有送达路径。

## 3. 问题清单

| 编号 | 问题 | 影响 | 建议 |
|---|---|---|---|
| **P0-1** | `docs/build/ci-cd.md` 停留在 v1.8.138（2026-09-15），且工作区还有一份未提交的改动（只改了本地化一行，主体仍错） | 排障表里的"症状→根因"指向不存在的步骤；新人按 SOP 跑会踩空 | 重写本文件为 v1.8.154 现状；把"文档随工作流同步"写进发布 SOP |
| **P0-2** | 重名护栏整条链路缺失（脚本/核心/测试全无），但 `.gitignore:122` 注释、`docs/code_review/duplicate-type-detection-test-plan.md` 仍当它存在 | 假护栏：以为有防线，实际重名只能靠编译期炸；文档与记忆持续引用幻影 | 二选一：**恢复** `duplicate_type_scanner.dart` + `check_duplicate_types.dart` 并以 `continue-on-error: true` 挂到 build.yml；或**清理**文档/.gitignore/记忆中的引用。建议前者（Q11/Q16 的收敛成果需要护栏守住不回退） |
| **P1-1** | `check_large_files.mjs` 恒 `exit 0`，实测 10 个文件超限，规则与门禁脱节 | ">200 行须拆分"是软约束，存量会继续膨胀 | 拆成两级：存量写死白名单（继续警告）+ 新增超限文件阻断；或保持警告但写进 `$GITHUB_STEP_SUMMARY` 让 Actions 面板可见 |
| **P1-2** | `flutter test` 仅 5 个测试文件，采集层靠真实硬件/进程，无 mock 通道 | Windows runner 上若沙箱限制进程采集，测试可能假红 | 为采集层加平台接口 + fake 实现，CI 断言 fake；真实硬件断言留给手动 |
| **P1-3** | Node 包版本被强制等于 App 版本（`package.json` + `package-lock` 根包参与版本门禁） | 每次 bump 多改 2 个文件；`package-lock` 用 `onlyFirst` 依赖"根包字段在 packages 之前"这一脆弱事实 | 保留（有护栏），但在 `check_version_consistency.mjs` 顶部注明这是**刻意耦合**——避免后人当冗余删掉 |
| **P2-1** | `build.yml:66` 注释写"原型×5 / 落地页×3"，实际各 3 项，总计 13 | 误导排障计数 | 注释改"13 个检查项" |
| **P2-2** | `extract_release_notes.mjs` 用 `process.cwd()` 拼 CHANGELOG 与输出路径 | CI 里 cwd=仓库根所以过；本地子目录跑会误报"CHANGELOG 不可读" | 改基于 `import.meta.url` 定位根目录 |
| **P2-3** | `pages.yml` 构建未传 `--strict`，GA 缺失时静默降级 | 统计配置断了没人知道 | 加 `workflow_dispatch` 输入 `strict`，日常 false、按需 true；或在 deploy 后校验产物含 GA 片段 |
| **P2-4** | build.yml 无 step summary | 门禁结果要点开日志才能看 | 末尾追加 summary（门禁通过项 + 大文件清单 + 产物路径） |

## 4. 后续增强（按性价比）

1. **消幽灵门禁 + 修文档**（P0-1/P0-2）：一天内可完成，收益最大。
2. **门禁结果可视化**（P1-1 / P2-4）：`$GITHUB_STEP_SUMMARY` 零成本。
3. **采集层 mock**（P1-2）：让 `flutter test` 在 Windows runner 上稳定，否则测试门禁价值有限。
4. **产物签名**：SmartScreen 是桌面分发最大的转化损耗，接入 Azure Trusted Signing。
5. **自动 bump/tag**：`release-please` 或自建脚本，消掉 13 处版本展示位的手工同步面。
6. **CI 缓存 `build\windows` 中间产物**：当前全量构建 3–5 分钟，缓存后约省一半（收益有限，排第 6）。

## 5. 复核记录（本次执行到的命令）

- `node scripts/check_version_consistency.mjs` → 通过，13 项全为 v1.8.154
- `node scripts/check_large_files.mjs` → 10 文件超限，退出码 0
- `git ls-files scripts/ .github/` → 5 个 `.mjs` + 3 个工作流全部入库
- `git log --diff-filter=D --all -- scripts/check_duplicate_types.dart lib/utils/duplicate_type_scanner.dart` → `c469e64`（删除提交）
- `git status --porcelain` → 工作区有 4 项未提交改动（`docs/build/ci-cd.md`、`lib/services/hardware_service_io.dart`、`server/index.js`、`.codebuddy` 已删）
