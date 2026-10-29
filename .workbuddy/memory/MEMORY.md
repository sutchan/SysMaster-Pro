# SysMaster-Pro 长期记忆（MEMORY.md）

> 跨会话稳定事实与用户偏好。短期细节见 `YYYY-MM-DD.md`。
> ⚠️ 2026-10-17 第 16 轮重大更新：项目已完成 M-24（Flutter/Dart 栈整体移除），迁移到 Rust + Tauri 2 + React/TS；版本权威源由 pubspec 改为 Cargo.toml。
> ⚠️ 2026-10-20 第 28 轮曾记载「本机无 Rust 工具链、native 从未编译通过」。**2026-10-21 第 30 轮自动化审查实测推翻该记载**：`C:\Users\Admin\.cargo\bin` 下 `cargo`/`rustc 1.99.0` 就位，`cargo fmt --check` / `cargo clippy --workspace --all-targets -D warnings` / `cargo test --workspace --locked`（默认 feature）全绿；`sm-sys --features native` 的 clippy 与 12 条单测亦全绿。根因：第 22/28 轮只查了 PATH 中的 cargo、未显式指定 `.cargo\bin` 路径即判「不存在」（违背「探测前先 `ls` 确认路径真实存在」纪律）。完成判定权仍在 CI（私有仓库 Actions 读不到），但本机现已可真实验证。

## 用户偏好（全局规则）
- 文档（.md）不拆分，即使 >200 行；仅代码文件（.ts/.tsx/.rs 等）>200 行须按职责拆分。
- 始终中文、精简直奔要点；源文件加语义化 id；每次改动 bump 最小版本且仅更新被改文件头注释。
- 提交信息 UTF-8 防乱码：用 write_to_file 写消息文件 + `git commit -F`（禁 node -e/echo 传中文）。远程 `sutchan/SysMaster-Pro`；提交显式 `-c user.name='Sut' -c user.email='xepinchan@qq.com'`。
- 如实红线：禁止「未经工具链验证 / 虚假成功」的完成声明（第 7/10 轮审查教训）。
- **会话间隙项目常被用户/并行 agent 大改**：每轮开始先 list_dir + git log + 实查版本/文件是否存在，快照与旧记忆不可信（第 16 轮亲历：用户并行执行 M-24 删 Dart 栈、重生成 lock、编译 src-tauri）。
- **replace_in_file 同文件并行会竞争漏编辑**：同文件多编辑须串行；大批编辑后必重读或用校验脚本核对真实落盘。cargo/npm 命令本机常审批超时跑不了。

## 项目事实（Rust/Tauri 时代）
- **Rust + Tauri 2 桌面应用**（仅 Windows 10/11 x64）。结构：`crates/`（sm-core 业务内核 / sm-sys 系统交互 windows-rs / sm-elevate 提权 / sm-app 用例门面）+ `src-tauri/`（Tauri 宿主，独立 workspace）+ `src/`（空目录 0 文件；React/TS 前端已于 2026-10-24 删除，改由纯 Rust Iced `crates/sm-ui` 重建）+ `site/` 零依赖静态落地页 + `docs/design/prototype/`（原型归档，不参与构建）。**`server/`、`prototype/` 根目录、`lib/`、`windows/`、`web/`、`pubspec.yaml` 等均已随 M-24（2026-10-17）+ v1.8.177 清理删除**。
- **Flutter/Dart 栈已移除（M-24，2026-10-17）**：`lib/`、`test/`、`windows/`、`web/`、`pubspec.yaml`、`analysis_options.yaml` 已删除，不再需要 flutter 工具链。
- **版本门禁 `scripts/check_version_consistency.mjs`**（表驱动，当前 15 项）：**唯一权威源 = `Cargo.toml [workspace.package].version`**（pubspec 删除后不再是权威源）。检查位：README 徽章(`Version-v`)/页脚、CHANGELOG 顶部小节、prototype `js/app.js` + `prototype.html` + `wireframes.html`、`site/index.html`(softwareVersion+versionBadge) + `site/app.js`、package.json、package-lock 根包、Cargo.toml、src-tauri/Cargo.toml、tauri.conf.json(version+title)。CHANGELOG 历史小节 / docs 文档版本 / site/DEPLOY.md 示例不校验。**src-tauri 是独立 workspace，版本须单独校验**。改版本号前必重读该脚本。
- 大文件门禁阈值 200（`check_large_files.mjs`，代码文件 >200 行阻断；`windows/` 排除项已随删除失效）。**⚠️ 该脚本曾随 round-41 `scripts/` 清理被误删、致 200 行规则仅停留文档无 CI 拦截；round-51（2026-10-28）等价重建并接入 `build.yml` `rust` job，扫描 `crates`/`src-tauri/src`/`src`（`.rs/.ts/.tsx/.js`），豁免 `site/app.js`/`site/index.html`，排除生成目录；本机实跑 65 文件 0 违规 exit 0。**
- 前端已重构为纯 Rust（Iced）：原 React/TS 前端（`src/`）于 2026-10-24 删除，UI 以 `crates/sm-ui` 重建；下列 React 栈（Zustand/`useSyncExternalStore`/`react-router-dom`）均已废弃，非现状。

## CI 与构建
- 流水线：`build.yml`（push 仅 main + PR→main 门禁；**单 job** 覆盖 Rust `fmt --check`/`clippy -D warnings`/`build --locked`/`test --locked`/`cargo-deny` + `src-tauri` 宿主门禁（fmt/clippy/build + cargo-deny，未 `--locked` 因宿主锁曾未入库）+ 前端 `npm ci`/`tsc`/`eslint`/`vitest` + node 护栏 `check_version_consistency`/`check_large_files`（后者 round-51 重建接入 `build.yml`；`check_workflows` 随清理丢失未重建，GH Actions 原生 YAML 校验已覆盖））；`release.yml`（tag `v*.*.*` 强校验 tag≡Cargo.toml→zip+SHA256→Release）；`pages.yml`（`site/**`→Pages）。Flutter job 已随 M-24 移除。
- concurrency.group 用提交 SHA；release.yml 分组键 `inputs.tag || github.ref_name`。
- 分支实况：`origin/dev` 陈旧，main 是事实活跃分支。私有仓库 GitHub API 查 Actions runs 返回 404，CI 结论须靠用户回传。

## 工具链（2026-10-21 第 30 轮实测订正 · 此前「无工具链」记载已作废；⚠️ 例外：自动化实例 d1fe77b2 沙箱 2026-10-24 第 45 轮实测本机**无 cargo**——`C:\Users\Admin\.cargo`/`C:\Users\admin\.cargo` 均不存在、`C:\Users` 不可见，Rust 门禁无法在此沙箱实跑，仅用户真实开发机可验证）
- **✅ 本机 Rust 工具链可用（2026-10-21 第 30 轮实测）**：`C:\Users\Admin\.cargo\bin` 下 `cargo`/`rustc 1.99.0` 就位（此前第 22/28 轮只查 PATH、未显式指定该路径即误判「不存在」）。**本机可真实验证**：`cargo fmt --all --check`、`cargo clippy --workspace --all-targets -- -D warnings`、`cargo test --workspace --locked`（默认 feature）全绿；`cargo clippy -p sm-sys --features native --all-targets -- -D warnings` 与 `cargo test -p sm-sys --features native`（12 测试）亦绿。**完成判定权仍在 CI**（私有仓库 Actions 读不到），但本机首轮实跑已闭合 Rust 全部门禁。
- **🔴 第 28 轮「本机无工具链」系误判（2026-10-21 第 30 轮实测推翻）**：第 28 轮声称 `C:\Users\Admin\.cargo` 不存在、cargo 无命中。2026-10-21 实测 `Test-Path C:\Users\Admin\.cargo\bin` = True、`cargo.exe --version` = 1.99.0、各门禁全绿。根因：彼时只查了 `PATH` 中的 cargo（未显式指定 `.cargo\bin` 路径），未做 `ls` 确认即判「不存在」。**纪律：推翻既有结论必须贴出可复现命令 + 其输出；探测前先确认路径真实存在（`ls` 而非 `which`）。**（注：第 27/29 轮「工具链可用」判断实际正确，曾被第 28 轮误推翻。）
- **native 未验证（第 22 轮前判「已编译」亦被推翻）**：第 22 轮在 `collection.rs`/`commands.rs`/`metrics.rs` 查出 **3 处编译期错误**（E0432 / E0599 / unused import），静默存活 9 轮；已于 **v1.8.178** 修复，但修复未经编译验证，待 CI 实跑判定。
- **前端验证（2026-10-23 第 40 轮实测订正）**：UNC 路径本身让 `tsc`/`eslint`/`vitest` 回退到 `C:\Windows` 输出帮助文本（**非代码缺陷，系环境**）；但将共享盘映射为盘符后即可本机跑通——`Y:` 已映射 `\\Tanas3\j_1t\Github`（注：`net use` 列示 `Y:` 已指向该父目录），故 `Y:\SysMaster-Pro` 下 `tsc --noEmit` / `eslint .` 均本机 exit 0。**真修复 [FIX-R1]**：round-37 新增 `src/shortcuts/contract.test.ts` 用 `node:fs/path/url` 却未声明 `@types/node` ⇒ CI `tsc` 门禁一直红（round-37 自称「tsc exit 0」系假阴性）；第 40 轮补 `@types/node@^22.20.5` + `npm install` 同步 lock 后 `tsc`/`eslint` 复测绿。`vitest run` 仍因本沙箱 worker 启动超时（~60s，forks/threads 均，延长至 300s 仍超时）未跑通——纯环境限制，CI 正常环境不受影响。⇒ 前端 `tsc`/`eslint` 门禁本机现已可验证（**⚠️ 第 45 轮订正：该结论假设 src/ 非空；当前 src/ 为空目录 0 文件，前端栈实际未落地，上述前端验证结论已失效，待前端实现后重测**）；`vitest` 仍由 CI 判定。
- 新纪律（第 22 轮）：**「命令退出码 0」≠「验证通过」**；经管道取 `$?` 得管道末端码；验证须不经管道直接取码 + 看到实干证据 + 不含帮助文本/回退横幅。升版/改写脚本的「成功」输出不可信，须由独立门禁（`check_version_consistency.mjs`）复核（`_bump_178.cjs` 曾把 7 文件写成 `1.8.178427`，靠门禁抓出）。
- **判断「锁文件漂移」前必先看 HEAD**（第 28 轮教训）：工作区文件可能是**未提交的回退**，而已提交版本才是正确的。第 28 轮据工作区误判「清单加 getrandom 但锁文件没同步」，写脚本批量改两份锁文件 + 把清单 `0.3` 改成 `0.4`，脚本捕获组有误产出**非法 TOML**；`git diff` 复核才暴露真相（已提交版本本来就对），遂 `git checkout` 还原。⇒ **动锁文件前先 `git show HEAD:<file>` 对照。**
- **本机极慢**：单个 node 门禁 5~90s，`npm ci --dry-run` 约 8 分钟，git 命令常超前台超时 ⇒ 一律 `run_in_background` + 等通知，不要 sleep 轮询。
- **可在本机真实验证的门禁**（第 28 轮全部 exit 0；**第 40 轮 2026-10-23 大幅扩展**）：node 护栏 `check_version_consistency.mjs`(15 项)/`check_large_files.mjs`(round-51 重建，此前随清理丢失)/`check_workflows.mjs`(仍丢失未重建)/`npm ci --dry-run`/`build/_audit_changed.cjs`；**第 40 轮新增 Rust 全门禁**（`cargo fmt --all --check` / `cargo clippy --workspace --all-features --offline -- -D warnings` / `cargo test --workspace --all-features --offline` **85 passed** / `src-tauri` 宿主 `cargo clippy -- -D warnings` 全绿）+ **前端 `tsc --noEmit` / `eslint .`**（经 `Y:` 盘映射绕 UNC，修复 `@types/node` 后全绿）。`vitest` 仍本沙箱 worker 超时，由 CI 判定。**⚠️ 2026-10-27 第 50 轮订正（自动化沙箱 `24dd82d5`）**：上述 Rust 全门禁「本机可验证」依赖沙箱装有 **Windows 10 SDK**；本实例实测**缺 Windows 10 SDK**（`kernel32.lib`/`ucrt.lib` 不存在，仅 8.1 + NETFXSDK），且 Git Bash `/usr/bin/link.exe`（coreutils）**遮蔽** MSVC 链接器——即便将 MSVC bin 前置 PATH 修正链接器，`cargo clippy`/`test`/`check -p sm-ui` 从零必 `LNK1181` 失败。仅 `cargo check` 对依赖 build script 已缓存（真实机器预编同步至共享盘）的 crate（sm-core / sm-sys native）复测 EXIT=0；`cargo fmt --all --check` 在 UNC 挂起。**⇒ Rust 全门禁真实验证权仍归 CI（`windows-latest`），本机「全绿」结论在 CI 回传前一律按「未经证实」对待；round 46/49「本机可真实验证全门禁」系对装有 SDK 的特定实例的过度声明，本论推翻。**
- 前端依赖新增必须同步进 package-lock，否则 `npm ci` 失败；`zustand` 已弃用（改用零依赖 store）。单测严禁直接调真实平台实现（须注入探针）。

## Windows 平台（强约束，历史 Dart 采集经验仍适用）
- Win11 22H2+ 无 wmic，统一 PowerShell Get-CimInstance/Get-Counter/typeperf，参数不带外层引号。
- 内嵌 PS：`@"`/`@'` 后紧跟换行；`$pid` 是 PS 自身变量，业务 PID 须注入。用临时 .mjs spawnSync 实跑验证。
- CIM 单位：容量 KB、MaxClockSpeed MHz；typeperf -sc 1 仅 2 行用 `lines[1]`。
- 「已安装程序」用注册表 `Uninstall\*`+`Wow6432Node`，绝不用 Win32_Product（82s 撞 30s 超时）。

## 编码纪律（Dart 历史 bug 根因，Dart 已删，留作迁移/审查参考）
- Dart 3.x：`catch (e, StackTrace st)` HARD ERROR→`catch (e, st)`；CastError/TypeError 继承 Error，外部解析统一 `on Object catch`。
- 空串首字符访问须 isNotEmpty 守卫；RangeError.index 陷阱→RangeError.range(index,0,max)。
- PowerShell→cmd /c 嵌套引号易被破坏⇒写临时 .bat 再 cmd /c；.bat 中文注释用 REM。子代理/搜索结论须亲核。

## 落地页与统计
- 无历史 GA/分析代码；GA4 ID 走 scripts/site-analytics-config.mjs+build-site.mjs 环境变量（正则 `^G-[A-Z0-9]{4,20}$`，缺失/非法/GA_ENABLED=0→移除整块）。占位符 `G-XXXXXXXXXX` 必命中→已加 GA_ID_PLACEHOLDER_PATTERN 过滤。`.env.example` 跟踪，`.env` ignore。

## Rust 迁移（任务来源 = `docs/tasks.md §0`，M-01~M-24，里程碑 MS-1~MS-4）
- 技术栈 纯 Rust（Iced）+ Tauri 2；React/TS 前端已于 2026-10-24 废弃重做（见 `crates/sm-ui`），不再使用 Zustand/`useSyncExternalStore`/`react-router-dom`。
- **迁移进度（订正）**：M-01~M-24 **后端（crates/src-tauri）代码完成**；**前端已重构为纯 Rust Iced（`crates/sm-ui`，P0 骨架 + P1 2 屏（启动项管理/设置）已写，P1 余 4 屏 + P2/P3 进行中；`src/` 空目录 0 文件，React/TS 前端已删）**。后端**已本机编译验证**（2026-10-21 第 30 轮实测：`cargo fmt/clippy/test` 全绿，含 `sm-sys --features native` 路径）。第 22 轮（v1.8.178）修 9 项（含 3 处编译期错误、SEC-011 提权越界、结束进程虚假成功第 8 形态、大文件门禁没扫 Rust）；M-24 已完成（Dart 栈删除 + 版本权威源切 Cargo.toml + v1.8.179 文档重组）；第 30 轮（2026-10-21）修复 3 处真实缺陷（测试模块 `super` 路径 off-by-one 致 `E0432`、文档注释 `doc_lazy_continuation` 硬错、`registry_write` 测试依赖 native 专属 `run_hive` 致默认 feature 下 `cargo test --workspace` 编译失败），详见 `docs/code_review/code-review-2026-10-21-automation.md`。
- 剩余（均 CI 门控）：第 22 轮修复的 3 处编译验证、✅ check_large_files 已重建并验证 crates/ 生效（round-51，65 文件 0 违规）、各门禁 CI 实跑绿灯、Dependabot 漏洞修复、M-21 覆盖 ≥85%、切 v2.0.0 + release 打包（未签名）、SEC-012 token 换 CSPRNG（runas 接线前）、6 个 Rust 存量超限文件拆分、快捷键契约扫描等价重建。
- 红线不变：指标缺测 = null（前端渲染「未接入」，不编 0）；三态 PlatformCall 如实透传；回收站/清理禁命令拼接；ping 目标独立传参。

### 发布/收尾决策（第 19 轮 grilling 定案，2026-10-18）
- **进度**：M-01~M-24 **后端完成**；**前端已重构为纯 Rust Iced（`crates/sm-ui`，进行中：P0 骨架 + P1 启动项管理/设置 2 屏已写，P1 余 4 屏 + P2/P3 待推进）**。后端编译验证已闭合（2026-10-21 第 30 轮本机实跑 `fmt/clippy/test` 全绿、含 `sm-sys --features native`，且 HEAD 已合入 `origin/main` 闭合 Rust CI 门禁，当前 **v1.8.198**）；本机现可真实验证 Rust 门禁。第 30 轮另行修复 `registry_write.rs` 3 处真实缺陷（已落盘、未提交）。`sm-ui` 编译验证须走 CI `windows-latest`（沙箱缺 Win10 SDK，LNK1181）。
- **版本策略**：维持 1.8.x 补丁线直到 CI 全绿，**发布日切 v2.0.0**（重写 = SemVer MAJOR）。
- **签名**：无代码签名证书则**先出未签名包**，签名后补，不阻塞发布。
- **Dependabot**：默认分支 5 个依赖漏洞（1 high / 4 moderate）——**等 CI `cargo-deny` + Dependabot PR 精准定位后再逐条修**，禁止盲目 `cargo update`/`npm audit fix --force`（防破坏 `--locked` 与已编译 native）。
- **快捷键契约扫描（M-22 遗留）**：暂缓，待用户给出确切快捷键契约后再在 TS/Rust 目标等价重建（不凭猜写护栏）。
- **收尾待办**：CI 全绿 → 修 Dependabot 漏洞 → 切 v2.0.0 → release.yml 打包（未签名）→ README/CONTRIBUTING 全量 Rust 化复核。
