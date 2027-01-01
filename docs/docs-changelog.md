# 文件更新日志

> 当前文档版本：**1.8.225**（对应应用版本 v1.8.225，更新日期 2026-12-07）

## 1.8.225 (2026-12-02 · 第 93 轮)
**代码审查 / 缺陷修复 / 规范对齐**：

- 修复网络连接 IPv4 与端口字节序反转、`Vec<u8>` 强转表头的对齐 UB、API 失败伪装 0 条；表缓冲改 `Vec<u32>` 并支持 `ERROR_INSUFFICIENT_BUFFER` 重试。
- 修复自启项禁用分支跨 hive 读取导致的「本 hive 有值却报找不到」；新增指定 hive 精确读取。
- 加固配置写锁与原子写：`.lock` / `.tmp` / `.bak` 均按完整文件名追加后缀；锁写入 PID + token，`Drop` 核对后删除；建锁失败清理、备份占用如实报错。
- 大文件扫描预算检查下沉到条目级；维护执行器改为进程级单例 + `try_lock` 重入守卫。
- UI 重操作全部异步化（启动项 / 进程 / 清理 / 整理 / 优化 / 维护），优化屏启动期不再重复 1 秒网络采样；日志过滤补「无匹配」空态；补 `nav:sidebar` / `topbar` / `input:network:target` / `input:logs:sanitize`。
- 196 行以上源码拆分：`connections_native` 拆 `format.rs` / `tests.rs`，`process` 拆 `update.rs`；原型 CSS 656 行拆 4 文件、`interactions.js` 605 行拆 5 文件、`data.js` / `tables.js` / `app.js` 各拆分并同步 `prototype.html` 加载顺序。
- 版本 1.8.225（10 展示位 + 双 `Cargo.lock`）；五项零依赖门禁通过；原型 Chromium 冒烟 0 pageerror；`cargo fmt` / Windows 目标 `check` 与 `clippy -D warnings` / 四 crate 单测本机通过；CI run `47004159372` 四 job 全绿，`RELEASE_READY=none` 未发 Release。
- **第 94 轮 · 单一版本源机制**：新增根 `VERSION` 为唯一权威源，`scripts/version_sync.mjs` 一条命令同步构建元数据、双锁文件、README / 站点 / 原型 / Tauri 配置与现行文档头；`check_version_consistency.mjs` 校验 54 个槽位并在 CI 阻断漂移。新增 `docs/standards/versioning.md`，同步架构 / 目录 / 文档格式 / CI 规范与项目规则 / 记忆；CI run `47631695913`（`ead08f97`）四 job 全绿；本轮不 bump 产品版本（1.8.225）。

- **第 95 轮 · GitHub SEO/GEO**：About 描述重写为 102 字并覆盖核心能力词，Topics 扩至 20 个；README 重构为约 250 行、13 个章节并补 Mermaid 架构与引用信息块；新增 `docs/standards/github-seo.md` 与零依赖体检脚本 `scripts/check_github_seo.mjs`（8 维加权 100 分，验收运行 100/100）。唯一历史 Release 重写为“历史 Flutter 版本”并清除旧仓库链接；Wiki 六页 + 侧边栏 + 页脚已发布；1280×640 社交预览已上传并嵌入 README。同步修正垃圾清理范围口径为“用户 `%TEMP%` / `%WINDIR%\Temp` 两类”、`blank_issues_enabled=false`、PR 模板槽位 `55/55`。**依赖安全**：`serde_json` 1.0.154 → 1.0.157（根与 `src-tauri` 双锁文件），处置 RUSTSEC-2026-0649 / 0650。本轮不 bump 版本（1.8.225），未发 Release。
- **第 96 轮 · PR-02 sm-ui 宿主能力**：`crates/sm-ui` 新增仅 Windows 目标依赖 `tray-icon 0.27`（`default-features = false`）与 `windows 0.62`、构建依赖 `embed-resource 3.0`，根 `Cargo.lock` 经 `cargo metadata --offline` 更新；`build.rs` 嵌入 `app.ico` 与 `VERSIONINFO`（版本取自 `CARGO_PKG_VERSION`，`manifest_required()` 失败即断构建）；新增 `icons.rs`（32bpp ICO → RGBA）、`win32.rs` + `win32/{monitor,util}.rs`（单实例互斥锁 / 按标题唤回 / 多显示器工作区 / 窗口几何）、`window_host.rs` + `window_host/{state,persist,tests}.rs`（关闭先落盘后隐藏、500ms 防抖、恢复越界回退、4 例单测）、`tray.rs`（打开 / 退出 / 左键唤回，三语 `tray.open` / `tray.quit` / `tray.tooltip`）；`main.rs` / `app.rs` / `app/{message,update}.rs` 接入标题版本号、窗口图标与事件订阅。新增 `docs/STATE.md` 为跨轮状态与已知坑唯一入口，`PROMPT.md` 同步指向；版本槽位 55 → 56。**门禁（本机）**：版本一致性 56/56 = v1.8.225、200 行门禁 109 文件 0 超限、文档契约 13/13 + L2 7/7、i18n 127 词条 / 124 引用 key、语义 ID 全部通过。**Rust 待 CI 验证**（本机链接失败 `link: extra operand`，fmt / clippy / build / test 与 GUI 冒烟未执行）；本轮不 bump 产品版本，未发 Release。

- **第 97 轮 · 全量静态审查与安全修复**：发布 workflow 切换并冒烟 `sm-ui.exe`；新增覆盖率必需 job、`--elevated` 子进程 / CSPRNG 文件握手 / `runas` / 五类白名单分发；修复 token `Debug` 泄露与 `Clone` 绕过一次性消费、诊断空目录导出、大文件取消后虚假完整成功、缺失 `PathBuf`；`native` 默认开启；补 10 屏视图 / 导航、并发配置写、握手与参数回归。通用审查脚本不支持 Rust（0 文件），改以人工审查 + Win32 签名核对，报告见 `reports/code-review-2026-12-21.md`。本机 fmt / 版本 56/56 / 200 行 / 文档契约 / i18n / 语义 ID / YAML / diff 检查通过；缺 x64 SDK 与链接工具，clippy / build / test / 覆盖率 / GUI / UAC 待 CI。任务仅转 🟡，不 bump 版本，`RELEASE_READY=none`。

## 1.8.224 (2026-12-02 · 第 92 轮)
**任务治理 + 运行时闭环（PR-18 / 19 / 20 / 22）**：

- **任务治理**：已完成项（`V-01`、`PR-18/19/20/22`）迁入 `tasks-done.md`；剩余任务按 P0→P3 重排并标注 2026-12-02 20:20 评估时间戳；格式与归档节保持一致。
- **PR-18 日志写入方**：`sm-core::maintenance::log` 新增文件层，统一 `append`（脱敏 + 时间戳）、`read_recent`、`archives`；2MiB 轮转、`%LOCALAPPDATA%` 路径；启动 / 手动维护 / 空闲维护三处写入。
- **PR-19 日志屏**：读取真实文件最近 200 行，关键字过滤、空态、读取失败提示、真实归档索引；移除「读取未接入」占位文案。
- **PR-20 空闲调度**：根订阅每分钟 Tick，`IdleTrigger` 30 分钟阈值 + 运行态重入守卫；触发后 `Task::perform` 后台内存整理，任何界面消息重置基准；结果回写维护屏并落日志。
- **PR-22 配置写锁**：`fs_atomic::write_replacing` 前置 `<目标>.lock` 协作锁（原子 `create_new`、2s 超时、陈旧锁回收），双实例串行写；新增 2 例锁单测。
- **已完成**：`V-01` 与 `PR-18/19/20/22` 均达 DoD 并迁入 `tasks-done.md`「第 92 轮任务治理」；最终 CI run `46875722714`（`767b3fa6`）四 job 全绿，文档终态提交 `308fa749` 经 run `46880582503` 复核全绿，`RELEASE_READY=none`，未打 tag、未发 Release。剩余阻塞仍为 G-1 / G-3 / G-5 / G-7。

## 1.8.223 (2026-12-02 · 第 91 轮)
**构建工作流审计 + 发版门 + 键盘导航**：

- **P0 链路断点**：`auto-release` 推 tag 用 `GITHUB_TOKEN`，GitHub 反递归规则导致 `release.yml` 的 `push.tags` 不触发 ⇒ 自动发布永不出产物；改为推 tag 后 `gh workflow run release.yml -f tag=<tag>`，job 补 `actions: write`。
- **P1 构建错版本**：`workflow_dispatch` 下 `github.ref=main`，原 checkout 未指定 ref ⇒ 用主干 HEAD 给旧 tag 发版；改为 `ref: inputs.tag || github.ref`。
- **P2 解析越界**：`release.yml` 的 `[workspace\.package\].*?\nversion` 可跨小节；改 `[^\[]*?` 限定。
- **兜底空 artifact**：版本解析失败时 fallback 上传仍执行；加 `steps.version.outputs.version != ''` 条件。
- **PR-06**：新增 CHANGELOG 小节校验 + exe `ProductVersion` / `FileVersion` 校验（容忍 `x.y.z.0`），与 tag 版本三者一致才打包。
- **PR-07**：新增 tag commit 的 `Windows Build` 全绿复核（REST `actions/runs?head_sha=`），并加 `actions: read` 权限。
- **PR-30**：`app/keyboard.rs` 订阅 `Ctrl+Tab` / `Ctrl+Shift+Tab` / `Ctrl+←` / `Ctrl+→`，`navigation::cycle()` 按模式在 6 / 10 屏间环绕；3 例纯逻辑单测。i18n 门禁新增代码引用缺键检查（117 key）；语义门禁新增 `screen:<id>` 容器与 10 屏 nav 覆盖检查。
- **标识统一**：`Screen::id()` 的 `DiskCleanup` 由 `disk-cleanup` 改为 `disk_cleanup`，与容器 Id / 根 Id / nav / i18n key 同源。
- **未完成**：键盘按键注入（GUI）归 `PR-14`；`release.yml` 发版门尚未真实触发（`RELEASE_READY=none`，G-1 未解）；其余 PR 见 `tasks.md` §B。
- **同步**：权威版本 1.8.223；10 展示位、双 `Cargo.lock`、`docs/build/ci-cd.md`、任务双文档与 CHANGELOG 同步。

## 1.8.222 (2026-12-02 · 第 90 轮)
**性能与规范对齐：采集异步化 + 屏根语义 Id 补齐**：

- **审查基线**：`docs/standards/ui-component-spec.md` §5.2（view 内禁止 IO / 重计算）、`naming-conventions.md` §4（禁止 UI 线程阻塞）、`module-design-spec.md` §4（单文件 ≤200 行）、`error-handling.md` §2（库代码禁 `unwrap`）。
- **真实缺陷（性能）**：`dashboard::update` 与 `network::update` 同步调用 `collection::collect_metrics` / `list_connections` / `probe_network_latency`，全部跑在 Iced 主循环上；测速等待上限 1500ms ⇒ 刷新期间窗口无响应。
- **修复**：两屏 `update` 改返回 `Task<Message>`，刷新经 `Task::perform` 异步执行、以 `Loaded` / `ProbeLoaded` 回填；新增 `crates/sm-ui/src/app/update.rs` 承接根分发（`app.rs` 已贴 200 行上限），异步屏 `Task::map` 回收、同步屏 `Task::none()` 收口。
- **语义 Id**：六屏补齐 `screen:dashboard` / `screen:startup` / `screen:disk_cleanup` / `screen:memory` / `screen:optimize` / `screen:settings`；连同原有 4 屏，`screen:<name>` 覆盖全部 10 屏，与外层 `screen-root:<id>` 形成双层定位。
- **拆分**：`connection_row` 自 `network.rs` 迁至 `network/rows.rs`（原文件 203 → 182 行），门禁恢复。
- **未完成**：其余 7 屏的同步采集（process / startup / disk_cleanup / memory / optimize / maintenance / logs）登记 `PR-25`；本机缺 x64 SDK，编译 / 测试 / GUI 冒烟结论仍以 CI 为准。
- **同步**：权威版本 1.8.222；10 展示位、双 `Cargo.lock`、`docs/standards/*` 与 `docs/current/*` 版本头、任务双文档与 CHANGELOG 同步。

## 1.8.221 (2026-12-01 · 第 89 轮)
**宿主依赖链升级：消除 glib 非健全公告（Dependabot #12）**：

- **告警事实**：`/security/dependabot/12` = `RUSTSEC-2024-0429`（GHSA-wrw7-89jp-8q8g，moderate），受影响包 `glib`，范围 `>= 0.15.0, < 0.20.0`，`src-tauri/Cargo.lock` 内为 `0.18.5`。
- **约束取证**：`cargo update -p glib --precise 0.20.0` 实测失败——`gtk v0.18.2`（`tauri 2.12.5` 的 Linux 后端）要求 `glib ^0.18`，单独升版不可行。
- **处置**：宿主 `tauri` 锁至 **2.13.0** ⇒ `tao 0.38.0` / `wry 0.58.2` / `gtk 0.19.0`（要求 `glib ^0.22`）/ `glib 0.22.11`，落在修复版本之外；`src-tauri/Cargo.toml` 仍为 `tauri = "2"`，无清单变更。
- **复核**：73 个新增 / 变更包经 OSV `querybatch` 批量查询，0 命中新增公告；升级链 MSRV 均 1.92 ≤ 工作区 1.99。
- **CI 红灯修复（第 89 轮补充）**：按 CI 日志逐轮推进 6 次推送，直至 `Windows Build` 全绿。除 `sm-sys/metrics.rs` 的 `thread::scope::spawn` 传调用结果而非函数项（E0277）、`sm-sys/metrics/ping.rs` 的 `validate_ping_target` 再导出未被外部使用（unused import）外，还修掉：`sm-app/collection.rs` 的 `E0283`；`sm-ui` 14 文件 43 处 `iced 0.14` API 对齐（`Space::new().width/height`、`Container::id`、单 `scrollable` 承载 10 屏、`button(text(..))`）；`sm-ui` clippy 5 项；`sm-core` 单测夹具自身缺陷；`src-tauri/Cargo.lock` 的 `cookie 0.18.3` / `url 2.5.9`（RUSTSEC-2026-0594 / 0592）；`build.yml` 自动发布 job 的 `awk` 贪婪解析 bug 与 `.gitattributes` BOM。
- **CI 结论**：run `46632328985`（commit `603812b6`）四 job 全 success（`Rust gates` / `sm-ui (Iced) gates` / `Build Windows app` / `Auto release` 按 `RELEASE_READY=none` 正常跳过），第 87 轮以来首次全绿；`tauri 2.13.0` 宿主编译与产物上传已验证。
- **限制**：本机缺 x64 SDK 导入库（`LNK1181`），编译 / 测试 / clippy 结论全部取自 CI 日志。
- **发布准入复评（第 89 轮）**：G-6（用户数据原子写 / 备份 / 迁移）原判定证据为 v1.8.218 之前的「删旧文件 → rename」写法，已过时；现行 `prefs` / `window_state_io` 均走 `fs_atomic::write_replacing` + `schema_version` 门 + `.bak` 回退，单测 8+8 在 CI 通过 ⇒ **G-6 转 ✅**，八项 Gate 未达标 5 → 4（余 G-1 / G-3 / G-5 / G-7）。`RELEASE_READY=none` 未变。
- **同步**：权威版本 1.8.221；10 展示位、双 `Cargo.lock`、L2 文档头、`docs/current/` 版本头、任务双文档与 CHANGELOG 同步。

## 1.8.220 (2026-11-30 · 第 88 轮)
**产品级全仓审查：配置 schema 门补强 + 安全 sink 清零**：

- **审查范围**：`crates/` 86 个源码文件（重点 PR-21/PR-24 新落盘代码）、两 workflow、`docs/` 契约、`site/`、`scripts/` 门禁。
- **修复**：①`fs_atomic::schema_version` 统一判定，非整数 `schema_version` fail-closed（原先会被 `unwrap_or(0)` 当 v0 混过）；②`window_state_io` 的 `.bak` 回退补上 schema 门（与 `prefs` 口径一致）；③`site/app.js` 图标渲染弃 `innerHTML` 改 `DOMParser`+`appendChild`，`crates/` / `site/` / `scripts/` 范围静态安全 sink（`innerHTML` / `eval` / `shell:true` / `document.write`）0 命中；④窗口状态测试夹具字段名订正 `isMaximized`。
- **测试**：`prefs/tests.rs`、`window_state_io/tests.rs` 各 +1 例（非整数 schema_version fail-closed）。
- **同步**：权威版本 1.8.220；10 展示位、双 `Cargo.lock`、被改文件头注释、L2 文档头、`docs/current/` 版本头、任务双文档与 CHANGELOG 同步。

## 1.8.219 (2026-11-30 · 第 87 轮)
**任务清单治理 + 配置 schema 化 + 发布产物契约定版**：

- **PR-21（待 CI）**：`fs_atomic.rs` 重写（`CONFIG_SCHEMA_VERSION`、flush 后原子替换、`.bak` 成功后保留）；`prefs.rs` / `window_state_io.rs` 加 `schema_version` 门与 `.bak` 回退，`save_to` 注入版本字段；测试外移 `prefs/tests.rs`，两模块各新增迁移 / fail-closed / 备份回退用例。
- **PR-24（待 CI）**：`terminate.rs` 身份复核提取为 `verify_identity` 纯函数（`IdentityCheck { Unknown, Reused }`），空名 fail-closed；补齐空名 / PID 复用 / 大小写比对单测。
- **PR-01**：发布产物契约唯一处 `docs/ARCHIVE.md §5.1`（交付二进制目标态 = `sm-ui.exe`、过渡期 = `sysmaster-tauri.exe`、产物名 / 版本资源来源、`src-tauri` 退役能力迁移清单）；README 指针与两 workflow 注释统一口径。
- **PR-34**：`docs/ROADMAP.md §4.1` 对 R-05/06/07/10/11/12 逐项定论（R-07 做、R-12 暂缓、R-05/06/10/11 不做），R-11 入 §5 非目标；`tasks.md` §1 同步。
- **V-03**：`docs/current/openapi.yaml` 经 `swagger-cli validate` + `redocly lint` 双标准校验通过（补 `info.license.identifier` 与根级 `security: []`）。
- **同步**：权威版本 1.8.219；10 展示位、双 `Cargo.lock`、被改文件头注释、L2 文档头、`docs/current/` 版本头、任务双文档与 CHANGELOG 同步。

## 1.8.218 (2026-11-30 · 第 86 轮)
**代码审查整改与语义化标识落地**：

- **修复**：ping 探测改为独立线程读 stdout + 1.5s 截止（超时 kill 回收），并拒绝 `-` 开头目标；进程终止 PID 收敛为 4~65535；偏好/窗口状态改为 `.bak` 可回滚替换，消除丢配置窗口；日志脱敏移除生产路径 `unwrap()`。
- **重构**：`ping.rs` 209 行拆为 `ping.rs` + `ping/probe.rs`，公开 API 不变；新增 `sm-core/src/fs_atomic.rs`。
- **语义化标识**：10 屏统一 `screen-root:<id>`；新增 `scripts/check_semantic_ids.mjs` 并接入 CI（原型/站点 id 唯一、导航↔section、Rust 屏位 id 唯一）。
- **同步**：权威版本 1.8.218；10 展示位、双 `Cargo.lock`、L2 文档头、任务清单与项目记忆同步。

## 1.8.217 (2026-11-25 · 第 84 轮补充 2026-11-28)
**现行文档集（L2）建立与使用说明完善**：

- **新增**：`docs/current/` 共 7 份现行文档 + README 索引 + `openapi.yaml`；安装部署覆盖环境依赖、配置、多环境与验证，用户指南按 10 屏给出操作步骤，FAQ 含 14 类症状索引与故障排除流程。各篇补双向交叉链接。
- **修改**：`docs/INDEX.md`、`docs/standards/README.md` 登记 L2 入口；`docs/tasks.md` 补责任人与计划完成时间字段并纳入文档 / 验证 / 优化项；`.codebuddy/memory/MEMORY.md` 同步架构、决策、已知限制与待办索引。
- **修复 / 同步**：10 个展示位与双 `Cargo.lock` 成员版本同步至 1.8.217；失效信息清单中的旧版本号订正。

**第 84 轮任务治理（2026-11-28，文档与门禁补充，版本不变）**：

- **任务归档**：`docs/tasks.md` 的 `PR-05` / `PR-12` / `PR-25` / `PR-26` 与第 62~82 轮审查史迁入 `docs/tasks-done.md`；活跃视图只保留未完成项与最近一轮摘要，头部标注 2026-11-28 23:46 评估时间戳。
- **状态重评**：G-8 转 ✅（README L28 / L77 / L264 逐条收敛），G-1 / G-3 / G-5 / G-6 / G-7 维持未达标；D-01 / D-02 / D-03 / D-04 / D-06 / V-06 关闭，O-10 / O-11 关闭、O-12 部分完成，D-05 / O-06 改标门控。
- **新增门禁**：`scripts/check_docs_contracts.mjs`（13 命令 ≡ 13 OpenAPI 路径 + L2 文档双索引登记）、`scripts/check_i18n_parity.mjs`（120 词条三语非空 / 唯一 key），接入 `.github/workflows/build.yml` 的 `rust` job。
- **文档订正**：`docs/standards/README.md` 补登 L2 七份文档；`docs/current/07-optimization.md` 的 O-10 / O-11 / O-12 说明按当前实现更新。

## 1.8.216 (2026-11-15)
**临时文件统一存放（补强）**：
- `CONTRIBUTING.md` §2：`.tmp/` 明确为唯一固定且常驻的临时子目录，用完只清内容、不删目录；优先内联命令 / 复用固定文件名，避免堆积一次性脚本。
- `.gitignore` 补入 `/.screenshots/`（工具自建截图缓存，原 `/.tmp/` 未覆盖），并精化 `/.tmp/` 注释。
- 10 个展示位与双 `Cargo.lock` 成员版本同步至 1.8.216。

## 1.8.215 (2026-11-12)
**临时文件统一存放约定**：
- `CONTRIBUTING.md` §2「目录组织」新增 `.tmp/` 为临时文件唯一存放目录，用完即删、不入库；禁止在根目录或任何子目录散落临时文件。
- 需长期留存的审查/审计产物统一放 `/reports/`（同样不入库），与 `.tmp/` 不可混用。
- `.gitignore` 精化为 `/.tmp/`，历史散落命名（`.tmp-*`、`*_tmp*`）仅保留忽略、不再使用。
- 10 个展示位与双 `Cargo.lock` 成员版本同步至 1.8.215。

## 1.8.214 (2026-11-12 · 文档同步轮)
**全量文档↔代码一致性订正（Rust 现行实现口径）· 逐文件明细**：
- `docs/technical/安全设计.md`：**整篇重写**。原 Flutter/Dart 时代实现（`elevated_channel.dart`、C++ `elevated_helper`、AES-256-GCM 硬编码密钥示例、旧提权 op `stopService`/`killProcess`）→ 当前 Rust 安全模型：`sm-elevate` 5 类白名单 op + 一次性 token + 参数/路径边界校验（含「恰等于白名单目录」拒绝）+ **runas 拉起与 `--elevated` 分发未接线**显式标注；补 PID 越界与 fail-closed 复核、注册表 id 契约、`CollectList` 三态、缺测 `None`、日志脱敏。
- `docs/technical/数据存储与访问.md`：**整篇重写**。SharedPreferences / SQLite / 加密 JSON / 二进制性能数据 → 现行两类明文 JSON 落盘（`sysmaster_prefs.json`、`window_state.json`）、原子写与宽容解析语义、已弃用方案对照表。
- `docs/technical/开发环境搭建.md`：**整篇重写**。Flutter SDK 安装 / `flutter pub get` / `flutter build` / Flutter DevTools / Dart 规范 → rustup + MSVC 2022（含 Windows SDK 必要性说明）+ 与 CI 对齐的门禁命令表 + 常见问题（`kernel32.lib` 缺失、版本门禁、200 行门禁、`native` feature、Windows 覆盖式改名）。
- `docs/technical/测试策略与方法.md`：**整篇重写**。Flutter Test / Integration Test / Driver / Selenium / TestRail / Dart 示例 → `cargo test` 单测与 `tests/` 集成测试分层、`no_frontend_drift` 守卫、`cargo deny`、两道 Node 门禁、CI 门禁对照表；**明确「当前无覆盖率门禁」**，旧「≥75% / ≥80%」标为目标态。
- `docs/technical/README.md`：重写为 Rust 现行技术栈索引（Rust 2021 / Iced 0.14 / windows-rs / serde / getrandom / Tauri 2 / 纯静态 `site/`），**删除与子文档重复的章节**与占位联系方式（原 `sut@example.com`、`github.com/Tanox`），反馈渠道改为真实仓库地址。
- `docs/development/developer-guide.md`：**整篇重写**。「基于 Flutter 开发」、Dart/Provider/fl_chart 技术栈、`.NET Framework 4.8` 要求 → Rust 现行口径；环境搭建细节改为链接（去重）；新增代码库导航、新增功能标准流程（含新增屏位 5 步）、编码约定、原生层 6 条注意（字节单位 / NUL 终止 / 句柄释放 / 禁 `as` 截断 / 枚举错误 / `native` 门控）、UI 层 5 条注意（瞬态失效 / 可达性下沉到唯一写入点 / 主题令牌 / 同步阻塞如实标注）、提交与版本同步、10 类扩展场景速查。
- `docs/features/README.md`：模块映射表由 `lib/modules/*.dart` + openspec feature 改为 **crates 真实路径**并对齐当前 **10 屏**（含 2 个无独立模块文档的屏位标注）；新增跨层职责表、横向能力（偏好 / i18n / 不漂移守卫）、扩展指引。
- `docs/standards/architecture-spec.md`：订正 `sm-sys` 行「无法原生化者保留 PowerShell 离散参数调用」→ **已全部 windows-rs 原生化**，唯一外部进程为 `ping.exe`（`Command::arg` 独立传参）。
- `docs/standards/module-design-spec.md`、`docs/architecture/project.md`：「覆盖率 ≥80%」硬要求 → **目标态**标注（当前无覆盖率门禁，落地任务见 `tasks.md` PR-13）。
- `CHANGELOG.md`：`1.8.214` 小节补齐**上一轮 28 项代码缺陷修复**（UI 编译阻断 ×2 / `tf` 二次替换 / 瞬态残留 / 专家屏绕过 / 语言混杂 / 过期测速 / 英文语法；核心层 NaN 与脏数据 / 溢出 / 脱敏 / fail-closed / TCP 状态 / 超大窗口；系统层 NUL 越界 / 注册表 id 契约 / 长度单位 / REG_SZ NUL / PID 截断 / 复核 fail-open；提权空参与目录边界；200 行拆分），并新增 `docs` 小节。
- `crates/sm-sys/src/connections.rs`（代码注释）：头注释「解析 PowerShell 采集的原始输出」→ 真实采集已由 `connections_native.rs` 原生实现，本模块为纯解析层。

**已抽样核对、与代码一致故未改动**：`README.md`（10 屏 / Iced 0.14 / 4 CI job / 提权未接线 / 13 个系统层门面）、`docs/architecture/{README,project,tech-stack}.md`、`docs/build/ci-cd.md`（4 job 与 `build.yml` 一致）、`docs/standards/architecture-spec.md`（除上述 1 处）、`docs/development/{UPGRADE_FLUTTER_VS2026,VS2026_SUPPORT,windows_app_build_spec}.md` 与 `docs/architecture/architecture.md`（已正确标注「历史归档」并指向现行规范）、`docs/features/` 下 9 篇模块文档、`docs/openspec/specs/*`（R-13 前 Flutter 规范归档）。

**仍需人工确认 / 待分批处理**：
1. **头部版本冻结 vs 全局一致**：`docs/ARCHIVE.md` §5 规定「文档头部版本冻结保留历史原貌、禁止批量回刷」，故 50+ 现行文档头仍停在 1.8.205 / 209 / 210。若要求「所有文档头显示当前版本」，须先修订该约定（牵动面大）。
2. **未逐篇订正的归档型文档**（仍含 Flutter/Dart 内容但已带归档横幅）：`docs/testing/`（8 篇）、`docs/operations/`（5 篇）、`docs/user-guide/`（5 篇）、`docs/installation/`（3 篇）、`docs/design/`（`component_library.md` 29 处 / `interaction_standards.md` 27 处 / `design_system.md` 9 处）、`docs/development/`（`开发规范.md` / `架构设计.md` / `ui_specification.md`）、`docs/features/` 9 篇模块文档。建议每批 3~5 篇推进。
3. **安装与使用指南**：`docs/installation/` 3 篇未纳入本轮，是否以本轮重写内容为骨架改为 Rust 版，需确认目标读者。
4. **API 说明**：项目无独立 API 文档；API 事实分散于 `standards/architecture-spec.md`（`sm-sys` 13 个门面）、`technical/安全设计.md`（`sm-elevate` 5 op + token）、`features/README.md`（10 屏映射）。是否新建 `docs/api/` 待定。
5. **代码注释**：本轮仅修 `connections.rs` 一处；建议按关键词（`PowerShell` / `Dart` / `Flutter` / `.dart` / `lib/`）对全仓注释做专项核查。
6. **编译与单测结论**：本机缺 Windows SDK（`kernel32.lib`），`cargo build/test` 无法链接；上一轮 28 项修复的验证结论**以 CI 为准**（`sm-ui` job 此前疑似长期为红，本轮已修两处编译阻断，请确认 Actions 结果）。
7. **提权未接线（M-12）**：文档已标注「需管理员权限的动作当前不可用」；是否在 UI 侧显式禁用相关入口（而非点击后仅见失败提示）需产品决策。
8. **覆盖率门禁落地**（`tasks.md` PR-13）：引入 `cargo llvm-cov` 时须明确统计口径（是否计入未引用文件），并同步本轮标注为「目标态」的 3 处文档。

## 1.8.214 (2026-11-09)
**CI clippy 门禁修复**：
- `crates/sm-sys/src/metrics.rs` 两处 `clippy::redundant-closure` 修复：`s.spawn(|| f())` 改为 `s.spawn(f)`，行为不变。
- 10 个展示位与双 `Cargo.lock` 成员版本同步至 1.8.214。

## 1.8.213 (2026-11-09)
**CI cargo-deny 门禁修复**：
- `deny.toml` 的 `[licenses] allow` 补入 `BSL-1.0`、`CC0-1.0`（Iced 0.14 传递依赖 `clipboard-win` / `error-code` / `hexf-parse` 所用许可），消除 `cargo deny check` 的 licenses FAILED。
- 10 个展示位与双 `Cargo.lock` 成员版本同步至 1.8.213。

## 1.8.212 (2026-11-09)
**CI clippy 门禁修复**：
- 修复 `crates/sm-core/src/maintenance/mod.rs` 的 `clippy::let-and-return`（`-D warnings` 下为 error），改为直接返回 `match` 表达式；行为不变。
- 该 lint 此前被 fmt/build 门禁失败遮挡，随格式化与锁一致性修复推进至 clippy 阶段后显现；本机缺 MSVC 链接器无法本地跑 clippy，由 CI 复核。
- 10 个展示位、双 `Cargo.lock` 成员、被改文件头注释同步至 1.8.212。

## 1.8.211 (2026-11-09)
**CI fmt 门禁修复 + 版本同步**：
- `CHANGELOG.md` 新增 1.8.211 小节；本文件顶部版本同步。
- 10 个源文件按 rustfmt 重排并更新头注释版本（仅被改动文件，§11.3）。
- 新增 `crates/sm-ui/src/app/message.rs` 与 `crates/sm-ui/src/startup/rows.rs`：按 200 行规范把 `app.rs` 的根消息枚举、`startup.rs` 的行渲染按职责拆出（拆分后 188 / 173 行），`pub use` 重导出保持外部契约不变。
- 本机缺 MSVC 链接器，未做编译验证；`cargo fmt --all --check`（含 CRLF 模拟）、版本门禁、大文件门禁、双 workspace `cargo metadata --locked` 全部通过。
- 10 个展示位与双 `Cargo.lock` 成员版本同步至 1.8.211。
- 其余现行文档头部按 §11.3「未改动不回刷」保持 1.8.210；`RELEASE_READY` 保持 `none`。

## 1.8.210 (2026-11-09)
**全量文档一致性审查（第 74 轮）· 逐文件明细**：
- 根 `README.md`：Iced 徽章 0.13→0.14；监控能力收敛到 `SystemMetric` 真实字段；提权代理标为「骨架 / runas 未接线」；删除虚构的「清空回收站」勾选项；版本展示位同步。
- 根 `CONTRIBUTING.md`（L1 SSOT）：错误载荷改为 `Result<T, String>` + `PlatformCall<T>`；日志设施 / 5 级日志改为如实标注；三态构造器名订正；语义 id 补 Iced 0.14 例外。
- `docs/standards/`（11 份）：`doc-format` 模板占位符；`error-handling` / `naming-conventions` / `state-management` / `module-design-spec` 删除 thiserror / 虚构错误枚举 / 虚构 `SystemMetric` 签名；`ui-component-spec` 与 `standards/README` 去掉 `id()` API；`testing-standard` 命令对齐 CI；`architecture-spec` 补第 4 个 CI job 与就绪门；`directory-structure` 统一根 docs 清单。
- `docs/architecture/`（现行 3 份）：`tech-stack` iced 0.14；`project` / `README` 提权如实标注、crate 依赖与数据流返回值订正、横幅去版本硬编码。
- `docs/build/ci-cd.md` / `docs/code_review/`（4 份）：Node 门禁措辞、CI 命令、4 job、SEC-001~013 编号语义与锚点、清单中虚构 API / 未生效门禁的去伪。
- `docs/INDEX.md` / `docs/tasks.md` / `docs/security-regression.md` / `docs/openspec/`（2 份）：导航术语、屏位状态、轮次、版本头部、失效链接、历史 Dart API 作废标注、章节层级。
- `.github/`（2 份）/ `site/DEPLOY.md`：Iced 版本断言、失效相对链接、`npx` 命令。
- **L3 归档横幅**：核查并统一横幅中的现行技术事实（Iced 0.14 / 版本指向权威源），历史正文与头部版本按 `docs/ARCHIVE.md` §3 冻结不回刷；相关改动由本轮与并行提交共同落地，最终无独立待提交差异。
- **源码注释类**（6 处）：`Cargo.toml`、`sm-ui/src/main.rs`、`sm-core/src/models/metric.rs`、`sm-sys/src/lib.rs`、`src-tauri/src/{main,commands}.rs` 的 crate 数 / 依赖版本 / 命令数 / Dart 路径残留；`tauri.conf.json` 窗口标题版本漂移。
- 版本同步至 1.8.210（10 展示位 + 双 lock + 被改文档头）；`RELEASE_READY` 保持 `none`。

## 1.8.209 (2026-11-09)
**生产就绪基线 + 自动发布就绪门**：
- `docs/tasks.md`：新增 §A 生产就绪差距基线（8 Gate / 八维 / 四阶段）与 §B 最小模块总表 `PR-01`~`PR-34`；补第 71~73 轮摘要；§B 为唯一执行口径
- `README.md` / `CONTRIBUTING.md` §10·§11.4 / `docs/build/ci-cd.md` §1·§2.4 / `docs/architecture/tech-stack.md`：自动发布描述对齐显式就绪门（`.github/RELEASE_READY`）
- 新增 `.github/RELEASE_READY`（默认 `none`）；`build.yml` `auto-release` 增就绪门校验；`.gitignore` 补 `.tmp/` 忽略
- 版本同步至 1.8.209（10 展示位 + 双 lock 成员 + 被改文档头）

## 1.8.208 (2026-11-08)
**任务看板审查 + 审查体系索引/流程订正**：
- `docs/tasks.md`：§0.1 ⑥ 去括号嵌套重复；N-3 条目改为「lock 成员版本随 bump 自动同步」；§1 R-03 覆盖修正为 SEC-001~013（对齐 `security-regression.md`）并补记 i18n 6 例单测；头部版本/轮次同步
- `docs/code_review/README.md`：最新报告指向第 68 轮；状态节补 v1.8.203~207 治理演进；`process.md`：横幅措辞对齐 ARCHIVE §5、§4 去陈旧版本硬编码、头部回补
- `docs/build/ci-cd.md`：头部版本 1.8.206 → 当前
- 版本同步至 1.8.208（10 展示位 + 双 lock 成员 + 被改文档头）

## 1.8.207 (2026-11-07)
**全面文档↔代码一致性审查与修订（60+ 份）**：
- README：工作流表补 auto-release、构建命令对齐 CI（`--locked`）、补 MSRV 1.99、仪表盘字段收敛到 `SystemMetric` 真实能力
- `module-design-spec.md`：接口签名真实化（`Result<_, String>` / `TrimResult` / `startup/` 目录 / 进度回调）+ 新增 sm-app 门面 13 API 表；`architecture-spec.md` / `directory-structure.md`：目录树补全至真实文件、去正文硬编码版本
- `tech-stack.md`：提权订正为 `asInvoker` 最小权限（原 `requireAdministrator` 与代码不符）
- `ARCHIVE.md`：L3 清单改逐文件粒度（现行文档移出冻结）；openspec 定位统一为「历史需求锚点」
- 横幅层批量订正 61 份：`已退出应用交付路径` → `过渡宿主（CI 仍构建并交付二进制）`；版本引用改为「以根 `Cargo.toml` 为准」
- 版本同步至 1.8.207（10 展示位 + 双 lock 成员 + 被改现行文档头部）

## 1.8.206 (2026-11-07)
**自动发布链路落地（全绿即发布）**：
- `.github/workflows/build.yml` 新增 `auto-release` job：`rust` / `sm-ui` / `windows-app` 三门禁全绿且 `main` push 时，自动解析权威版本 → 定版护栏（`CHANGELOG.md` 须含本版本小节）→ tag 幂等护栏 → 推送 `v<ver>` tag，交由 `release.yml` 完成 GitHub Release 发布
- `docs/build/ci-cd.md` 新增 §2.4（链路与双护栏）、更新 §1 总览与发布现状；根 `CONTRIBUTING.md` §10/§11.4 改为全自动发布链路
- 版本同步至 1.8.206：9 展示位 + 根 `Cargo.lock`（5 成员）+ `src-tauri/Cargo.lock`（4 成员，含修复 1.8.198 → 1.8.206 的 `--locked` 构建阻断漂移）+ 被改文档头

## 1.8.205 (2026-11-07)
**全量文档对齐 v1.8.204 代码现实（10 屏 / F-1 / F-4）**：
- 根 README 修正功能清单与界面语言章节的自相矛盾；INDEX / standards / code_review / architecture / user-guide / ROADMAP / tasks / openspec / build 逐项去过时表述
- `.github/` 三份社区文档与根 CONTRIBUTING.md 单一权威源对齐（Iced 0.13、10 屏、版本真值不硬编码）
- 全量文档头元信息同步至 1.8.205（更新日期 2026-11-07）；历史归档正文与变更历史不改
- **规范体系收口**：根 `CONTRIBUTING.md` 扩写为唯一权威完整开发规范（14 章，含术语基线/命名/目录/提交/分支/审查/CI 矩阵/版本/文档治理/安全红线/可复制门禁清单）；新建 `docs/ARCHIVE.md`（三层文档模型 + L3 归档清单 + 冻结规则 + 统一横幅模板 + 重复文档登记 + 受保护对象）
- **消除冲突**：`.github/CONTRIBUTING.md` 降为指针（去 Iced 0.14 / 8 种 type / 错误门禁命令 / `develop` 分支）；PR 模板补齐 10 种 type 与真实 CI 命令、链接改仓库根路径；`standards/README.md` 声明唯一权威源与上游文档登记、去掉正文硬编码版本；`doc-format.md` 模板改用 `X.Y.Z` 占位符并补归档冻结条款
- **一致性订正**：`INDEX.md` 登记 SSOT 与归档索引、订正「过渡宿主 CI 仍构建 exe」；`crates/sm-ui/src/main.rs` 注释修正 i18n 路径为 `i18n/`

## 1.8.204 (2026-11-07)
**F-4 界面多语言落地（简体中文默认 → 繁体中文 → English）**：
- 新增 `crates/sm-ui/src/i18n/` 三语字符串表（`mod.rs` 逻辑 + `table.rs` 数据）；全部 10 屏 + 应用壳/导航文案经 `t()`/`tf()` 取得
- 设置屏语言切换即时生效；语言偏好持久化（`UiPrefs.language`，旧文件 serde 默认回退 zh-CN）
- 语言优先级写入全局规范：`docs/openspec/AGENTS.md §0` 硬约束 + `docs/standards/l10n-standard.md` 重写
- README「界面语言」、`docs/INDEX.md`、`docs/standards/README.md` 同步更新

## 1.8.203 (2026-11-05)
**任务看板推进 + P2 专家屏落地**：
- `docs/tasks.md` 更新未完成项优先级与状态并记录本次时间戳；已完成项迁入 `docs/tasks-done.md`
- `crates/sm-ui` 新增 4 个专家屏（进程管理 / 网络连接 / 日志查看 / 定时维护）、`screen.rs` 屏位枚举、`nav.rs` 令牌导航；`crates/sm-core` 新增 `prefs` 偏好持久化；`sm-sys` 新增 ping 目标语义校验

## 1.8.202 (2026-11-04)
**文档与开发规范全面对齐纯 Rust（Iced）主线**：
- 重写 `docs/standards/` 全部 10 项规范（naming-conventions / architecture-spec / directory-structure / doc-format / testing-standard / error-handling / state-management / ui-component-spec / module-design-spec / l10n-standard），消除 Flutter/Dart 遗留表述与 `CONTRIBUTING.md` 的命名矛盾
- `docs/code_review/`（standard / process / checklist / README）审查工序收口为 Rust 门禁；安全基线映射至 `sm-sys`/`sm-elevate`（SEC-001~013）
- `docs/INDEX.md` 修正架构矛盾（site 仅为介绍页，非应用前端）；`site/` 路由表替换为 Iced 屏位映射；`docs/openspec/AGENTS.md` 横幅更新为「重构已完成」
- 提交信息格式 / 分支管理 / PR 流程 / 版本策略统一以根 `CONTRIBUTING.md` 为单一权威源（去重）

## 1.8.200 (2026-11-03)
**任务看板重构（活跃视图分离）**：
- `docs/tasks.md` 重定位为**仅未完成任务清单**（3 项工程未完成任务 + 10 项开放路线图）
- 已完成任务明细与第 1~61 轮审查史完整迁入子页 `docs/tasks-done.md`
- 交叉引用订正：`docs/INDEX.md`/`docs/ROADMAP.md` 任务追踪定位由 `tasks.md §0.6` 改为 `tasks.md §1`；M-01~M-24 历史拆分指向 `tasks-done.md`；修正两文件版本漂移（1.8.197→1.8.200）

## 1.8.198 (2026-10-29)
**任务文档单一来源最终落实**：
- `docs/tasks.md` 成为任务记录唯一来源（剩余/未完成任务 + 路线图任务 R-01~R-13 迁入 §0.6）；`ROADMAP.md` 退化为纯路线图（战略方向/非目标/状态定义），不再追踪任务
- 删除随 R-13 重写作废的 Flutter 时代任务清单 `docs/development/development-tasks.md`、`docs/development/remove-demo-data-tasklist.md`（注：1.8.138 条所述"已删除于 v1.8.131"当时未真正落地，本次最终删除）；已完成明细保留于子页 `docs/tasks-done.md`
- 同步清理 `docs/build/ci-cd.md`、`docs/standards/directory-structure.md` 对上述两文件的死链引用；`docs/INDEX.md` 任务清单条目标注为唯一来源并指向 tasks-done 子页

## 1.8.166 (2026-10-15)
**主要更新（Rust 重构文档化，R-13 启动）**：
- **`docs/tasks.md` 新增 §0「Rust 重构任务拆分」**：技术选型决策表（Rust + Tauri 2 + React 18/TS/Vite + 一次性重写，2026-10-15 与用户确认）、目标架构（src/ + crates/ workspace）与 Flutter 分层映射、6 条迁移原则（吸收 10 轮审查教训）、**M-01~M-24 任务清单（P0 基础设施 / P1 系统能力 / P2 逐屏 UI / P3 质量护栏）**、MS-1~MS-4 里程碑门禁、与 T-xx / R-xx 编号关系
- `README.md`：徽章切换（Rust 重构进行中 / Tauri 2）、技术栈表双态化（当前 vs v2.0 目标）、顶部重构横幅
- `docs/INDEX.md`、`docs/ROADMAP.md`：新增 R-13（Rust/Tauri 全面重写，🔵 进行中）；R-11 跨平台改 ⏸（v2.0 后评估）；非目标中 Provider/Riverpod 条目随栈失效（改 Zustand）
- `docs/architecture/`：README（§11.2 技术栈演进改为 Rust 重写）、tech-stack（目标技术栈表 + §8 规划重写）、project（技术栈/目录/构建/环境双态化 + Rust 命名与格式对照）、architecture.md（重构横幅）
- `docs/standards/`、`docs/development/`、`docs/technical/`、`docs/testing/`、`docs/features/`、`docs/design/`、`docs/build/`、`docs/installation/`、`docs/operations/`、`docs/openspec/`（13 份 spec）、`.github/`：全量插入 Rust 重构横幅与 v2.0 对照说明，历史审查报告（code_review/code-review-*、audit-*）保持原样
- 说明：本轮为**文档阶段**（M 任务开发尚未开工）；Flutter 主线代码只读冻结、仅修 P0 缺陷

## 1.8.138 (2026-10-02)
**主要更新**：
- 任务管理 SSOT 迁移：development-tasks.md → tasks.md，成为项目唯一任务来源；删除旧文件 development-tasks.md、remove-demo-data-tasklist.md（已全部完成于 v1.8.131）
- INDEX.md 新增 tasks.md 引用，标注为"唯一任务来源（SSOT）"
- 后续所有任务记录仅写入 docs/tasks.md，不在其他文档重复维护

## 1.8.89 (2026-09-09)
**主要更新**：
- 全量同步文档版本展示位至 v1.8.89（pubspec.yaml 权威源）：docs/ 与 docs/openspec/ 下 55 篇文档头「文档版本/文件版本/对应应用版本/Document Version」统一（此前滞后至 1.8.72 / 1.8.52）
- 修正 `docs/README.md` 错误表述：原称"系统信息/磁盘分析/系统清理/计划任务/维护任务等模块已于 v1.8.17 移除"，实际这些模块已重新接入为真实导航路由（截至 v1.8.89 共 18 个路由）；§2.4 新增"已接入导航但暂无独立文档的功能路由"表
- 保留历史记录：`CHANGELOG.md` 历史小节标题、审计时项目版本（v1.8.40）、原型评审对象版本（v1.8.29）不作篡改

## 1.8.72 (2026-09-01)
**主要更新**：
- 文档版本展示位全量对齐至 v1.8.72（pubspec.yaml 权威源）：docs/ 下 52 篇文档头「文档版本/文件版本/对应应用版本/Document Version」统一，ROOT README 徽章与正文同步
- `ROADMAP.md` §7.1 补充 UAC 提权代理交付记录（v1.8.66，最小权限架构 + C++ 代理白名单 + Dart 临时文件握手通道）
- `项目架构规范.md` §3.2 核心模块表新增「提权代理模块」并补变更历史 1.8.72 行
- `technical/安全设计.md` §2.3 新增提权代理实现小节（白名单/参数校验/不拼 shell/一次性 token 握手/作用域收敛）
- 同步根 CHANGELOG 至 v1.8.72（含 v1.8.66–v1.8.72 测试补齐、i18n 收敛、openspec 复核）

## 1.8.52 (2026-08-27)
**主要更新**：
- 清零 CI lint（173 issue）：修复 memory_cleanup_service 缺失 import、测试 const 误用
- 批量修复 @override/花括号/冗余转义/多余 import/pubspec 依赖排序
- 同步全站版本展示位至 v1.8.52

## 1.8.51 (2026-08-27)
**主要更新**：
- 新增内存清理模块数据模型 `memory_cleanup_models.dart` 与配套单元测试（test/models、test/services）
- 拆分 `memory_cleanup_service.dart` 逻辑，提升可测试性
- 删除遗留脚本 `scripts/migrate_imports.py`
- 同步 CHANGELOG 至应用版本 v1.8.51

## 1.8.50 (2026-08-26)
**主要更新**：
- 文档全量同步：将 docs/ 与 docs/openspec/ 下全部 55 篇文档的「文档版本 / 文件版本 / 对应应用版本 / Document Version」字段统一至 v1.8.50（与 pubspec.yaml 权威源对齐）
- 修正 `user_guide.md` 的 `Corresponding Application Version` 字段 1.8.27 → 1.8.50
- 保留历史记录：`CHANGELOG.md` 历史小节标题、`encoding-audit` 审计时项目版本（v1.8.40）、`prototype_audit` 评审对象原型版本（v1.8.29）不作篡改

## 1.8.27 (2026-08-24)
**主要更新**：
- 文档同步：统一 docs 下 51 篇滞后文档（1.8.14）版本展示位至 v1.8.27，修正 `windows_app_build_spec.md` 文档头 frontmatter `version`
- 修正功能计数矛盾：docs/openspec/README 与 docs/README 误写「15 个已交付 feature」，统一为「10 个已交付 feature（+ 3 个占位）」；docs/openspec/README 标题口径同步
- 清理 features 模块内嵌陈旧 `// 文件版本: 1.0.13/1.0.15` 注释
- 同步 `docs/features/spec.md`、`docs/CHANGELOG.md` 当前文档版本至 v1.8.27

## 1.8.14 (2026-08-20)
**主要更新**：
- 文档同步：统一 docs 下 55 篇滞后文档（1.8.11/1.8.12）版本展示位至 v1.8.14
- 修正 `docs/project.md` 目录结构：移除不存在的 `assets/`、`build/`、`dist/`、`data/`，补全 `lib/services/`（file/network/storage/system）与真实子目录
- 同步 `docs/README.md`、`docs/ROADMAP.md` 版本展示位

## 1.8.13 (2026-08-20)
**主要更新**：
- 修复 CI `flutter test` 失败：`recycle_bin_deletion_test` 的 `sendToRecycleBin` 测试改为仅验证不安全路径拦截纯逻辑，兼容无桌面 CI runner（Session 0）
- 文档同步：统一全站版本展示位至 v1.8.13（根 README 页脚、`prototype.html`、各文档头），清理 features 冗余副本

## 1.8.11 (2026-08-20)
**主要更新**：
- 测试：修正 `PathValidator.isPathSafe` 测试断言以匹配真实实现语义（绝对路径为安全、相对路径/含 `..`/`~` 为不安全）

## 1.8.10 (2026-08-20)
**主要更新**：
- 测试：新增 `test/` 目录与 `PathValidator` 单元测试（`isPathSafe`/`isExtensionAllowed`），修复 CI `flutter test` 因缺少 `test/` 目录而失败

## 1.8.9 (2026-08-20)
**主要更新**：
- 清理 Flutter 3.31+ 废弃 API：`Switch.activeColor` → `activeThumbColor`/`activeTrackColor`（6 处）
- `Color.withOpacity()` → `Color.withValues(alpha:)`（8 处）、`ColorScheme.surfaceVariant` → `surfaceContainerHighest`

## 1.8.8 (2026-08-20)
**主要更新**：
- 修复 `sysmaster_theme.dart` 的 `ThemeData` 参数名错误：`themeExtensions` → `extensions`，消除 undefined_named_parameter

## 1.8.7 (2026-08-20)
**主要更新**：
- 修复多处 Flutter 组件闭合括号（expected_token）：`settings_screen` 侧边栏、`toast.dart`、`disk_analyzer_screen` 磁盘使用条、`performance_optimizer_screen` 的 `Semantics`

## 1.8.6 (2026-08-20)
**主要更新**：
- 修复 `analyzeFileTypes` 返回类型：`FileCategoryStats` → `List<FileTypeDistribution>`，新增 `FileTypeInfo → FileTypeDistribution` 映射，移除未使用的 `FileCategoryStats` 死代码

## 1.8.5 (2026-08-20)
**主要更新**：
- 修复 `network_monitor.dart` 多处 raw string 未插值 bug、命令注入风险（`OwningProcess` 经 `int.tryParse` 校验）
- 修复 `c_drive_analyzer_screen` 扫描 Timer 泄漏；`maintenance_report_generator` 导出路径增加 `PathValidator.isPathSafe` 校验；`c_drive_cleaner` 错误信息脱敏

## 1.8.4 (2026-08-20)
**主要更新**：
- 修复 `system_info_screen` 非 const 包裹（invalid_constant）、`c_drive_analyzer`/`disk_analyzer_core` 构造字段失配，补充缺失类型定义与 import

## 1.8.3 (2026-08-20)
**主要更新**：
- 修复 `system_cleaner_optimizer` PowerShell `$_` 插值误判、多处 import 缺失、相对 import 路径错误（7 个文件 15 处 `../` → `../../`）、变量名冲突与未使用代码清理

## 1.8.2 (2026-08-20)
**主要更新**：
- 修复 `app_localizations` 重复定义与缺失键、清理/优化/分析服务构造契约失配、`PathValidator.isPathSafe` 裸调用、settings 子目录相对 import 错误、多 screen 括号错乱与枚举无效值，移除未使用 import

## 1.8.1 (2026-08-19)
**主要更新**：
- 修复 `OptimizationType` 枚举缺失导致的编译错误，清理历史 `CleanupHistory`/`ProcessDetail` 构造契约失配，恢复系统清理/优化服务真实方法调用，移除多余类型强转与未使用 import

## 1.8.0 (2026-08-19)
**主要更新**：
- **全量文档规范审查与乱码修复**：逐文件人工修复 25+ 个文档的历史编码损坏乱码（U+FFFD，约 1900 处），采用「逐文件上下文词典 + 验证清零」方法
- **box 图乱码恢复与重建**：将 ~460 处 box 图框线乱码全部恢复或重建（目录树竖线、box 图顶边、lib 目录树、模块-服务-模型分层图、存储层次/数据关系图、测试生命周期图、错误层次表），**`docs/` 全库 U+FFFD 清零**
- **重构 `docs/features/spec.md` 功能模块总览**：GBK 编码 + 废弃路径 `docs/openspec/specs/features/` + 旧模块清单 → 重写为 UTF-8、对齐 openspec 15 个 feature（`docs/openspec/specs/<feature>/spec.md`）、修正模块映射与扩展指南路径；全库废弃路径清零
- **清理 `docs/README.md` 死链**：重写过时 OpenSpec 索引，移除 `AGENTS.md`/`AAGENTS.md`（拼写错误）、失效 `changes/*` 提案、`specs/CHANGELOG.md` 等失效引用，与 `docs/openspec/README.md` 分层导航；修正 "Windowss" 错别字
- **修复 `docs/文档格式规范.md` 模板版本号**：正文示例 `1.7.0`、文末 `1.1.0` 统一为 `1.7.2`
- **清理根目录遗留临时脚本**：删除 `repair_feat2*.mjs`
- 同步文档版本展示位至 v1.8.0，与根 CHANGELOG / pubspec / README 保持一致

## 1.7.2 (2026-08-19)
**主要更新**：
- 全量同步项目文档版本展示位至 v1.7.2：README、各 `spec.md`、技术/开发/测试/运维/用户指南、UI 与国际化规范等 50+ 文档头部「文档版本/文件版本/对应应用版本」统一对齐
- 补齐 docs/CHANGELOG.md 缺失的 1.7.2 版本小节，与根 CHANGELOG 保持同步
- 修正陈旧模块文档版本号（内存清理 1.0.13、网络监控 1.0.14、用户指南 1.0.16 等）对齐至 v1.7.2

## 1.7.1 (2026-08-19)
**主要更新**：
- 修复严重 bug：`ScheduledTaskService.createTask` 新建任务被 `_loadFromStorage` 清空（顺序错误）
- 修复 `CDriveCleanerService.close()` 误销毁全局 `LogManager` 单例
- 安全加固：注册表清理/启动项优化改为只读扫描；`disk_space_analyzer` 删除路径加 `isPathSafe` 校验
- 修复 `PerformanceMonitorProvider.dispose()` 调用不存在的 `close()` 方法
- 修复 PDF 报告为纯文本问题（改为构造合法 PDF 1.4）
- 修复 `network_monitor` StreamController 泄漏、`_formatBytes` 数组越界、`cleanJunkFiles` success 误报、`settings_provider` 持久化失败不回滚
- 10 个 screen 根 key 对齐 openspec id（screen-monitoring/screen-memory/screen-disk/screen-system-clean/screen-optimize/screen-process/screen-startup/screen-network/screen-maintenance/screen-logs）
- 版本升至 v1.7.1

## 1.7.0 (2026-08-19)
**主要更新**：
- 维护结果页补全优化建议展示（`OptimizationSuggestionsCard`）与摘要总耗时，对齐 openspec `maintenance-tasks` 的 `OptimizationSuggestionList`/`RunResultSummary` 需求
- 修复 `TaskTemplateService.createTemplate` 的 `name` 参数被忽略问题，改为唯一识别键并去重；`deleteTemplate` 参数更名 `templateName` 明确按名匹配
- 清理 `scheduled_task_manager.dart` 死代码 `_getNextWeeklyRun` 与注释残留，`ScheduledTaskService` 全部 `print` 统一为 `debugPrint`
- 拆分超 200 行文件：`task_results_card.dart`（拆出 `performance_metrics_card.dart`）、`maintenance_result_screen.dart`（拆出 `current_result_tab.dart`/`confirm_delete_dialog.dart`）、`scheduled_task_manager.dart`（拆为 service/storage/simulation/mapper 多模块）
- 清理项目根目录遗留开发工具脚本
- 版本升至 v1.7.0

## 1.6.6 (2026-08-19)
**主要更新**：
- 同步全部项目文档版本展示位至 v1.6.6（README、docs/README、architecture/spec.md、tech_stack.md、docs/openspec/README）
- 补齐 docs/CHANGELOG.md 缺失的 1.6.1~1.6.5 版本小节，与根 CHANGELOG 对齐

## 1.6.5 (2026-08-12)
**主要更新**：
- 文件删除改为移入 Windows 回收站（软删除，可恢复）：覆盖系统清理、C 盘清理、磁盘分析器、维护报告等全部删除路径，新增 `CommandExecutor.sendToRecycleBin` 安全实现
- 修复 `scripts/build_app.ps1` 构建脚本：改用脚本目录定位仓库根、增加 PATH 回退，规避硬编码路径与语法脆弱点
- 删除未引用的死代码 `lib/modules/system_info_queries_a.dart` 与 `system_info_queries_b.dart`，并合并 `system_info_queries.dart` 中重复的 CPU 时钟解析逻辑
- 代码审查清单新增"禁止文件头版本注释"项，从根源消除首行版本号漂移
- 新增最小单元测试集 `test/command_executor_test.dart`，覆盖 PID/路径安全校验与回收站边界

## 1.6.4 (2026-08-12)
**主要更新**：
- 为全部 20 个 Screen 根 Scaffold 补充语义化 Key（screen-*）
- 为 7 个设置子页根 Column、main_layout 根 Scaffold、chart_widget 根 SizedBox 补充语义化 Key

## 1.6.3 (2026-08-12)
**主要更新**：
- 统一所有 lib 源文件头版本注释至 v1.6.3
- 对齐版本号：pubspec/README/docs/architecture/docs/tech_stack/CHANGELOG
- 持续推进 openspec 与 prototype 原型对齐

## 1.6.2 (2026-08-12)
**主要更新**：
- 清理根目录散落文件：删除被忽略的构建日志与 IDE 项目文件
- 迁移 `security_best_practices_report.md` 至 `docs/technical/`，同步两处引用
- 删除空目录 `lib/pages/`、`docs/openspec/reports/`
- 强化 `.gitignore` 显式忽略构建日志与 `*.iml`

## 1.6.1 (2026-08-12)
**主要更新**：
- 按职责拆分超 200 行源码文件为单一职责子模块，保持公开 API 不变
- models 层采用 re-export 模式：主文件仅导出子模块，外部 import 路径不变
- modules 层抽取纯函数/服务到 `*_impl`/`*_parts`/`*_fetchers` 子文件
- 统一 `LogManagerErrorSink` 双参错误回调签名

## 1.6.0 (2026-08-10)
**主要更新**：
- 完善进程管理模块：实现完整 ProcessManagerScreen（进程列表、搜索、排序、统计、操作菜单）
- 将 ProcessManagerService.getProcesses 由模拟数据改为 PowerShell Get-Process 真实采集（CPU/内存/用户/状态）
- 修复 setProcessPriority 使用不存在的 Set-ProcessPriority cmdlet，改用 PriorityClass 赋值
- 实现 suspendProcess/resumeProcess 真实线程挂起/恢复（kernel32 SuspendThread/ResumeThread）
- 提取对话框组件至 process_manager_parts.dart，主界面文件符合 200 行拆分规则
- 补充进程管理模块多语言文案（en/zh 及 zh_TW 回退）
- 修复启动项管理 enableStartupItem 此前为占位空实现（仅 log 返回 true），现真实写回注册表 Run 键（配合禁用缓存恢复路径）
- 激活占位的 StartupManagerProvider，使其真实对接 StartupManager 采集与切换启动项

## 1.5.4 (2026-08-10)
**主要更新**：
- 为所有 UI 容器（Container）包裹 Semantics(identifier: ...) 语义化标识，便于运行时调试与无障碍定位
- 涉及 widgets/（toast、badge、skeleton、side_navigation、metric_card、card、accordion）与 screens/（about、settings、system_info、system_cleanup、system_optimizer、log_viewer、maintenance_result、cleanup_history、disk_analyzer、performance_optimizer、appearance/performance/navigation 设置）共 22 个文件
- 同步 pubspec.yaml 与各改动文件头版本至 v1.5.4

## 1.5.0 (2026-08-10)
**主要更新**：
- 完善项目文档体系，统一各文档头部版本号至 v1.5.0，消除文档与代码版本（pubspec.yaml）不一致
- 修正 tech_stack.md 依赖版本事实错误（fl_chart ^0.69.0、url_launcher ^6.2.0、shared_preferences ^2.2.2）
- 修正 technical/spec.md 技术栈表（移除未使用的 http/Riverpod，统一 window_manager/fl_chart 版本）
- 修正 features/spec.md 模块列表：去重"定时任务/计划任务"，补全仪表盘、关于、C盘清理、清理历史等真实模块
- 修正 features/计划任务模块.md：明确任务为本地 JSON 存储（非 Windows 任务计划程序），标注 executeTask 为占位实现
- 修正 project.md 目录结构与文件命名规范（lib/screens、snake_case 命名）
- 重写损坏文档 installation/spec.md、operations/spec.md、testing/spec.md（修复 GBK 乱码并修正过时内容）

## 1.4.1 (2026-06-08)
**主要更新**：
- 代码审查与优化，修复潜在的语法错误和性能问题
- 全面检查国际化支持，确保11种语言翻译全覆盖
- 代码规范检查，确保符合项目规范文档要求
- 对齐OpenSpec规范，确保功能实现一致性
- 重构settings_screen.dart，从1486行拆分为7个独立组件：
  - navigation_settings.dart
  - appearance_settings.dart
  - behavior_settings.dart
  - performance_settings.dart
  - notification_settings.dart
  - logging_settings.dart
  - advanced_settings.dart
- 更新所有文件版本号至v1.4.1
- 修复StreamController和Timer资源管理问题
- 更新README文档，同步当前功能和使用说明

## 1.4.0 (2026-04-15)
**主要更新**：
- 优化项目目录结构，合并页面目录，统一模型管理
- 重新组织服务文件，按照功能模块分类
- 简化文档结构，将 openspec 文档迁移到 docs 目录
- 更新所有文件的版本号为 1.4.0
- 完善代码错误处理机制，提高应用鲁棒性

## 1.1.0 (2026-01-07)
**主要更新**：
- 修复全部 openspec 文档的编码问题，恢复中文内容
- 统一项目版本号为 1.1.0
- 规范文档头部注释日期格式为 YYYY-MM-DD HH:MM

## 1.0.17 (2026-01-04)
**主要更新**：
- 全面更新架构设计文档，明确服务层位置和作用
- 更新功能模块规范，添加配置模块
- 验证 API 服务文档与实际代码一致性
- 完善内存清理模块文档，同步数据结构

## 1.0.16 (2026-01-01)
**主要更新**：
- 全面审查并优化 openspec 规范文档，确保符合 OpenSpec 规范要求
- 统一测试覆盖率要求为 85%，更新所有相关文件
- 完善文档元信息，添加缺失的作者信息
- 验证所有功能模块文档的准确性和一致性

## 1.0.15 (2025-12-25)
**主要更新**：
- 完成技术栈转换，移除所有 Python 和 Node.js 相关代码
- 统一使用 Dart 和 Flutter 框架开发
- 修复 spec_utf8.md 文件内容不完整问题
- 同步更新所有文件版本号

## 1.0.14 (2025-12-21)
**主要更新**：
- 生成详细的项目开发进度报告
- 完善测试规范文档，添加模板测试支持
- 更新进程管理模块，添加模板测试功能
- 修复测试超时问题，确保所有测试用例通过
- 更新项目架构规范和模块详细配置
- 优化命名与代码风格规范

## 1.0.13 (2025-12-18)
**主要更新**：
- 实现了所有功能模块的代码开发，包括进程管理、内存清理、定时任务和维护任务模块
- 更新功能模块规范文件至 1.0.11 版本
- 更新 README.md 日期为 2025-12-18
- 完善项目文档结构

## 1.0.12 (2025-12-17)
**主要更新**：
- 更新 README.md 日期为 2025-12-17
- 重写 project.md 文件，与项目规则保持一致
- 完善项目规范文档结构
- 统一文档格式和内容

## 1.0.11 (2025-12-15)
**主要更新**：
- 修复并更新文件格式规范，版本提升至 1.0.11
- 更新文档格式要求，明确使用 UTF-8 without BOM 和 CRLF
- 完善文档结构和最佳实践
- 更新 README.md 文件日期

## 1.0.10 (2025-12-14)
**主要更新**：
- 统一所有文件版本号为 1.0.10
- 修复文件编码问题
- 优化文档内容

## 1.0.9 (2025-12-05)
**主要更新**：
- 统一所有文件版本号为 1.0.9
- 统一所有文件更新日期为 2025-12-05
- 修复文件的链接引用问题
- 优化文件目录结构

## 1.0.8 (2025-12-04)
**主要更新**：
- 完善功能模块文件
- 更新架构设计文档
- 优化开发规范

## 1.0.7 (2025-11-30)
**主要更新**：
- 新增系统优化模块文件
- 完善网络监控模块文件
- 更新测试策略文档

## 1.0.6 (2025-11-28)
**主要更新**：
- 新增维护任务和维护结果格式文件
- 完善系统清理模块文件
- 更新安装部署指南

## 1.0.5 (2025-11-25)
**主要更新**：
- 新增定时任务模块文件
- 完善日志管理模块文件
- 更新开发环境搭建指南

## 1.0.4 (2025-11-22)
**主要更新**：
- 新增磁盘空间分析模块文件
- 完善内存清理模块文件
- 更新数据存储与访问文件

## 1.0.3 (2025-11-20)
**主要更新**：
- 新增系统信息监控模块文件
- 完善进程管理模块文件
- 更新安全设计文件

## 1.0.2 (2025-11-18)
**主要更新**：
- 新增性能监控模块文件
- 完善网络监控模块文件
- 更新架构设计文件

## 1.0.1 (2025-11-15)
**主要更新**：
- 新增启动项管理格式文件
- 完善开发规范
- 更新文件指南

## 1.0.0 (2025-11-10)
**主要更新**：
- 初始文件版本
- 完成核心功能模块文件
- 建立文件整体结构