# SysMaster-Pro 长期记忆（MEMORY.md）

> 跨会话稳定事实与用户偏好。短期细节见 `YYYY-MM-DD.md`。
> 本文件已合并瘦身（第 58 轮，2026-10-31）：去重工具链反复勘误史，仅保留权威结论。

## 用户偏好（全局规则）
- 文档（.md）不拆分，即使 >200 行；仅代码文件（.rs/.ts 等）>200 行须按职责拆分。
- 始终中文、精简直奔要点；源文件加语义化 id；每次改动 bump 最小版本并更新被改文件头注释。
- 提交 UTF-8 防乱码：写消息文件 + `git commit -F`（禁 node -e/echo 传中文）；远程 `sutchan/SysMaster-Pro`，显式 `-c user.name='Sut' -c user.email='xepinchan@qq.com'`。
- **如实红线**：禁止「未经工具链验证 / 虚假成功」的完成声明。
- **会话间隙项目常被用户/并行 agent 大改**：每轮先 list_dir + git log + 实查版本/文件是否真实存在，旧记忆不可信。
- 同文件多编辑须串行；大批编辑后必重读或用校验脚本核对真实落盘。

## 项目事实（Rust/Tauri 时代）
- **Rust + Tauri 2 桌面应用**（仅 Windows 10/11 x64）。结构：`crates/`（sm-core 业务内核 / sm-sys 系统交互 windows-rs / sm-elevate 提权 / sm-app 用例门面）+ `src-tauri/`（Tauri 宿主，独立 workspace）+ `crates/sm-ui`（纯 Rust Iced 前端，2026-10-24 起替代 React/TS，`src/` 已删空）+ `site/` 零依赖静态落地页 + `docs/design/prototype/`（原型归档，不参与构建）。Flutter/Dart 栈已于 M-24（2026-10-17）整体移除。
- **版本权威源 = `Cargo.toml [workspace.package].version`**（当前 **v1.8.201**，round62 实跑门禁确认）。门禁脚本 `scripts/check_version_consistency.mjs`（表驱动，不校验 `Cargo.lock`）。
- **大文件门禁 200 行**（`scripts/check_large_files.mjs`，round-51 重建并接入 `build.yml` `rust` job，扫描 `crates`/`src-tauri/src`/`.rs/.ts/.tsx/.js`，豁免 `site/app.js`/`site/index.html`）。
- **发布决策（第 19 轮）**：维持 1.8.x 补丁线至 CI 全绿；重写发布切 **v2.0.0**（SemVer MAJOR，政策 A 已拍板）；无签名证书先出未签名包。

## CI 与构建
- `build.yml`：push main + PR→main 门禁——Rust `fmt/clippy -D warnings/build --locked/test --locked/cargo-deny` + `src-tauri` 宿主门禁 + `sm-ui` 独立 job（隔离 iced/wgpu 重编译）+ node 护栏（版本一致性 / 大文件）。`release.yml`（tag `v*.*.*` 强校验 tag≡Cargo.toml → zip+SHA256）。`pages.yml`（`site/**`）。
- 分支：`origin/dev` 陈旧，main 为事实活跃分支。私有仓库 GitHub API 查 Actions runs 返回 404，**CI 结论须靠用户回传**。

## 工具链（权威结论）
- **用户真实开发机**：`C:\Users\Admin\.cargo\bin` 下 `cargo`/`rustc 1.99.0` 就位，Rust 全门禁可本机验证（含 `sm-sys --features native`）。根因纪律：探测前先 `ls` 确认路径真实存在，勿只查 PATH（第 22/28 轮「无工具链」误判系此）。
- **⚠️ 自动化沙箱实例 `24dd82d5`**：**无 Bash/Shell 工具**（cargo/node/python/git 不可执行），且缺 Windows 10 SDK + `link.exe` 被 Git Bash coreutils 遮蔽 ⇒ 无法从零链接 iced/wgpu。**Rust/Node 全门禁真实验证权一律归 CI `windows-latest`**；沙箱内仅能做静态审查（人工 + Grep）。`code-reviewer` 技能 `LANGUAGE_MAP` 不含 `.rs` ⇒ 对 Rust 返回 0 分析，须人工替代。
- 纪律：①「命令退出码 0」≠「验证通过」，须不经管道直接取码 + 见实干证据；②动锁文件前先 `git show HEAD:<file>` 对照；③无 cargo 校验不盲改 `Cargo.lock`。

## Windows 平台（强约束）
- Win11 22H2+ 无 wmic，统一 PowerShell Get-CimInstance/Get-Counter/typeperf，参数不带外层引号。
- 内嵌 PS：`@"`/`@'` 后紧跟换行；`$pid` 是 PS 自身变量，业务 PID 须注入。用临时 .mjs spawnSync 实跑验证。
- 「已安装程序」用注册表 `Uninstall\*`+`Wow6432Node`，绝不用 Win32_Product。

## Rust 迁移进度（M-01~M-24）
- 后端（crates/src-tauri）代码完成，本机编译验证已闭合（第 30 轮）。
- 前端 `crates/sm-ui`：**P0 骨架 + P1 全部 6 屏已落盘**（dashboard/startup/settings/disk_cleanup/memory/optimize），**P2 四屏待推进**（进程管理/网络连接/日志查看/定时维护）；编译验证须走 CI `sm-ui` job（沙箱无 MSVC 链接器）。
- 红线：指标缺测 = null（前端渲染「未接入」，不编 0）；三态 `PlatformCall` 如实透传；回收站/清理禁命令拼接；ping 目标离散传参。
- 历史真实缺陷已闭环：结束进程 TOCTOU fail-closed（expected_name 全链路）、跨 hive 计数、回收站软删、日志脱敏、IPC 契约、SEC-012 token 换 CSPRNG。

## 已知待办（低危，沿用）
- **F-1**：UI 偏好（模式/主题）未跨重启持久化，待 P2 接 `sm-core::window_state_io`。
- **F-3**：ping 目标未做语义校验、令牌配色建议区分，待 P2。
- **F-5（锁漂移）**：`Cargo.lock` 4 本地 crate 仍 `1.8.198`（manifest 已 `1.8.201`，round62 门禁确认）；cargo/CI build 自愈合，不手工改锁。
- 收尾待办：CI 全绿 → 修 Dependabot 漏洞 → 切 v2.0.0 → release 未签名打包 → README 全量 Rust 化复核；M-21 覆盖 ≥85%；6 个 Rust 存量 >200 行文件拆分。

## 自动化执行（code-reviewer · 实例 d1fe77b2，第 1~9 次 2026-10-22→2026-11-04）
- 每轮全仓静态审查 + 安全专项 + 文档/记忆库同步。沙箱环境恒定无 cargo/rustc/MSVC 链接器，Rust 全门禁真实验证权归 CI；node v22.22.2 + python 3.13.14 可用。
- 第 9 次（2026-11-04，round62）：门禁 10/10=v1.8.201 + 大文件 68 文件全绿；安全专项 0 高危/中危；自动修复 N-2（版本脚本注释，已验证）；N-1/N-3/N-4 因无 cargo 验证留待 CI 绿。3 项 §0 工程任务（UI 重构 P2 / CI 回传 / 切 v2.0.0）始终为外部/决策门控，未伪称完成。F-5 锁漂移（lock 1.8.198 vs manifest 1.8.201）持续开放、cargo/CI 自愈合不手工改锁。
