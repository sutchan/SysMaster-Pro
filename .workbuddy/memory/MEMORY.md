# SysMaster-Pro 长期记忆（MEMORY.md）

> 跨会话稳定事实与用户偏好。短期细节见 `YYYY-MM-DD.md`。
> ⚠️ 2026-10-17 第 16 轮重大更新：项目已完成 M-24（Flutter/Dart 栈整体移除），迁移到 Rust + Tauri 2 + React/TS；版本权威源由 pubspec 改为 Cargo.toml；src-tauri native 代码已编译通过。

## 用户偏好（全局规则）
- 文档（.md）不拆分，即使 >200 行；仅代码文件（.ts/.tsx/.rs 等）>200 行须按职责拆分。
- 始终中文、精简直奔要点；源文件加语义化 id；每次改动 bump 最小版本且仅更新被改文件头注释。
- 提交信息 UTF-8 防乱码：用 write_to_file 写消息文件 + `git commit -F`（禁 node -e/echo 传中文）。远程 `sutchan/SysMaster-Pro`；提交显式 `-c user.name='Sut' -c user.email='xepinchan@qq.com'`。
- 如实红线：禁止「未经工具链验证 / 虚假成功」的完成声明（第 7/10 轮审查教训）。
- **会话间隙项目常被用户/并行 agent 大改**：每轮开始先 list_dir + git log + 实查版本/文件是否存在，快照与旧记忆不可信（第 16 轮亲历：用户并行执行 M-24 删 Dart 栈、重生成 lock、编译 src-tauri）。
- **replace_in_file 同文件并行会竞争漏编辑**：同文件多编辑须串行；大批编辑后必重读或用校验脚本核对真实落盘。cargo/npm 命令本机常审批超时跑不了。

## 项目事实（Rust/Tauri 时代）
- **Rust + Tauri 2 桌面应用**（仅 Windows 10/11 x64）。结构：`crates/`（sm-core 业务内核 / sm-sys 系统交互 windows-rs / sm-elevate 提权 / sm-app 用例门面）+ `src-tauri/`（Tauri 宿主，独立 workspace）+ `src/`（React 18 + TS + Vite 前端）+ `site/` 零依赖落地页 + `docs/design/prototype/`（原型归档，不参与构建）。**`server/`、`prototype/` 根目录、`lib/`、`windows/`、`web/`、`pubspec.yaml` 等均已随 M-24（2026-10-17）+ v1.8.177 清理删除**。
- **Flutter/Dart 栈已移除（M-24，2026-10-17）**：`lib/`、`test/`、`windows/`、`web/`、`pubspec.yaml`、`analysis_options.yaml` 已删除，不再需要 flutter 工具链。
- **版本门禁 `scripts/check_version_consistency.mjs`**（表驱动，当前 15 项）：**唯一权威源 = `Cargo.toml [workspace.package].version`**（pubspec 删除后不再是权威源）。检查位：README 徽章(`Version-v`)/页脚、CHANGELOG 顶部小节、prototype `js/app.js` + `prototype.html` + `wireframes.html`、`site/index.html`(softwareVersion+versionBadge) + `site/app.js`、package.json、package-lock 根包、Cargo.toml、src-tauri/Cargo.toml、tauri.conf.json(version+title)。CHANGELOG 历史小节 / docs 文档版本 / site/DEPLOY.md 示例不校验。**src-tauri 是独立 workspace，版本须单独校验**。改版本号前必重读该脚本。
- 大文件门禁阈值 200（`check_large_files.mjs`，代码文件 >200 行阻断；`windows/` 排除项已随删除失效）。
- 前端 store：**Zustand 已弃用**，`src/stores/system.ts` 改用 React `useSyncExternalStore` 零依赖外部存储（避免新增未锁定依赖导致 CI `npm ci` 失败）。react-router-dom 用 v7（`createBrowserRouter`/`RouterProvider`）。

## CI 与构建
- 流水线：`build.yml`（push 仅 main + PR→main 门禁；**单 job** 覆盖 Rust `fmt --check`/`clippy -D warnings`/`build --locked`/`test --locked`/`cargo-deny` + `src-tauri` 宿主门禁（fmt/clippy/build + cargo-deny，未 `--locked` 因宿主锁曾未入库）+ 前端 `npm ci`/`tsc`/`eslint`/`vitest` + node 护栏 `check_workflows`/`check_version_consistency`/`check_large_files`）；`release.yml`（tag `v*.*.*` 强校验 tag≡Cargo.toml→zip+SHA256→Release）；`pages.yml`（`site/**`→Pages）。Flutter job 已随 M-24 移除。
- concurrency.group 用提交 SHA；release.yml 分组键 `inputs.tag || github.ref_name`。
- 分支实况：`origin/dev` 陈旧，main 是事实活跃分支。私有仓库 GitHub API 查 Actions runs 返回 404，CI 结论须靠用户回传。

## 工具链（⚠️ 第 27 轮 2026-10-19 重大订正：历史「无工具链」记载被实测推翻）
- **✅ Rust 工具链实际可用（第 27 轮实测铁证）**：`/c/Users/Admin/.cargo/bin` 下 cargo/rustc **1.99.0** 存在（`rustup show` 确认 stable-x86_64-pc-windows-msvc active，rust-toolchain.toml 覆盖生效）。**铁证**：本轮 `cargo clippy` 实跑 27s/1m55s 并产出真实错误清单（根 workspace 2 处 doc_lazy_continuation；宿主 sm-sys native **56 处编译错误**）——「无工具链」系此前 9 轮误判（疑为并行 agent/用户间隙安装或探测方式错误）。⇒ **Rust 改动本机可编译验证，首次实跑判定点已从 CI 提前到本地**。
- **⚠️ native（sm-sys，feature=native）从未通过一次编译**：第 22 轮修 3 处只是冰山一角，第 27 轮宿主 clippy 实测 56 处（windows-rs 0.62.2 API 路径/缺失导入/签名，startup.rs/process.rs/network.rs 为主）。判定命令：`export PATH="/c/Users/Admin/.cargo/bin:$PATH" && cargo clippy --manifest-path src-tauri/Cargo.toml --all-targets -- -D warnings`。
- **前端链本机可跑（第 27 轮）**：`tsc --noEmit` 实跑输出真实错误（host.ts 隐式 any、main.tsx null Container；exit 2 真实失败码）；`npm ci` 实测失败（package.json 与 lock 不同步，缺 @rolldown/pluginutils/esbuild 0.28.2）——CI 前端门禁此前也会红。vitest 尚待 npm install 后重试（UNC 回退扫 C:\Windows 的老问题仍在）。
- 新纪律（第 22 轮，仍有效）：**「命令退出码 0」≠「验证通过」**；经管道取 `$?` 得管道末端码；验证须不经管道直接取码 + 看到实干证据 + 不含帮助文本/回退横幅。升版/改写脚本的「成功」输出不可信，须由独立门禁（`check_version_consistency.mjs`）复核（`_bump_178.cjs` 曾把 7 文件写成 `1.8.178427`，靠门禁抓出）。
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
- 技术栈 Tauri 2 + React 18/TS/Vite（Zustand 已弃用→零依赖 store）+ Rust crates。
- **迁移进度（订正）**：M-01~M-24 **代码全部完成（24/24）**，但**未经编译验证**（第 22 轮第 9 次确认本机无 Rust 工具链；vitest/tsc 亦不可用）。第 22 轮（v1.8.178）修 9 项（含 3 处编译期错误、SEC-011 提权越界、结束进程虚假成功第 8 形态、大文件门禁没扫 Rust）；M-24 已完成（Dart 栈删除 + 版本权威源切 Cargo.toml + v1.8.179 文档重组）。
- 剩余（均 CI 门控）：第 22 轮修复的 3 处编译验证、check_large_files 对 crates/ 生效确认、各门禁 CI 实跑绿灯、Dependabot 漏洞修复、M-21 覆盖 ≥85%、切 v2.0.0 + release 打包（未签名）、SEC-012 token 换 CSPRNG（runas 接线前）、6 个 Rust 存量超限文件拆分、快捷键契约扫描等价重建。
- 红线不变：指标缺测 = null（前端渲染「未接入」，不编 0）；三态 PlatformCall 如实透传；回收站/清理禁命令拼接；ping 目标独立传参。

### 发布/收尾决策（第 19 轮 grilling 定案，2026-10-18）
- **进度**：M-01~M-24 代码 24/24 完成但**未经编译验证**（第 22 轮查 3 处编译期错误+9 项修复，v1.8.178）；已推送 main 至 **v1.8.179**（含 1.8.178 修复 + 1.8.179 文档重组），CI 已触发但**结论须用户回传**（私有仓库 Actions 读不到；本机无工具链无法自跑）。
- **版本策略**：维持 1.8.x 补丁线直到 CI 全绿，**发布日切 v2.0.0**（重写 = SemVer MAJOR）。
- **签名**：无代码签名证书则**先出未签名包**，签名后补，不阻塞发布。
- **Dependabot**：默认分支 5 个依赖漏洞（1 high / 4 moderate）——**等 CI `cargo-deny` + Dependabot PR 精准定位后再逐条修**，禁止盲目 `cargo update`/`npm audit fix --force`（防破坏 `--locked` 与已编译 native）。
- **快捷键契约扫描（M-22 遗留）**：暂缓，待用户给出确切快捷键契约后再在 TS/Rust 目标等价重建（不凭猜写护栏）。
- **收尾待办**：CI 全绿 → 修 Dependabot 漏洞 → 切 v2.0.0 → release.yml 打包（未签名）→ README/CONTRIBUTING 全量 Rust 化复核。
