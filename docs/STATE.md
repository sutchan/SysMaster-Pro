# SysMaster-Pro 项目状态（STATE）

**文档版本**: 1.8.225
**更新日期**: 2026-12-07
**作者**: Sut
**对应应用版本**: 1.8.225

> 本文件是跨轮状态与已知坑的**唯一入口**：记录当前停在哪个任务、哪些结论已
> 验证、哪些仅落盘待 CI、下一步做什么。任务与验收口径仍以
> [`tasks.md`](./tasks.md) 为唯一来源，本文件不新增或变更任务项。
> 每次轮次结束前修订本文件，不建立第二份状态文件。

---

## 1. 项目定位与当前版本

- **定位**：Windows 10/11 64 位专属系统性能优化工具（系统监控 + 清理 / 优化）。
- **实现**：纯 Rust 工作区——Iced 0.14 桌面 UI（`crates/sm-ui`，10 屏）+
  `crates/{sm-core,sm-sys,sm-app,sm-elevate}` + `windows-rs` 原生 API；
  `src-tauri/` 为过渡宿主（独立 workspace，待 P3 移植后弃用）；`site/` 为纯
  HTML 介绍页（不是应用前端）。
- **权威版本**：仓库根 `VERSION` = **1.8.225**（本轮未 bump 产品版本）。

## 2. 当前进度（最新：第 96 轮 · 2026-12-07）

- **本轮任务**：`PR-02`（`sm-ui` 可执行产物可被构建）——代码已落盘并提交
  （`3affbd5f` 含源码与 `Cargo.lock`，本轮文档补齐另行提交），**Rust 编译 /
  clippy / test 结论待 CI 验证**。
- **PR-02 已落盘内容**：
  - `crates/sm-ui/Cargo.toml`：新增仅 Windows 目标的 `tray-icon 0.27`
    （`default-features = false`）、`windows 0.62`（5 个 Win32 feature），以及
    构建依赖 `embed-resource 3.0`；根 `Cargo.lock` 已离线更新。
  - `crates/sm-ui/build.rs`：构建期生成资源脚本并嵌入 exe 图标与 `VERSIONINFO`
    （版本取自 `CARGO_PKG_VERSION`，不写死；`manifest_required()` 失败即断构建）。
  - `crates/sm-ui/src/icons.rs`：内嵌 `src-tauri/icons/app.ico`，解析 32bpp DIB
    输出 RGBA，供窗口图标与托盘共用。
  - `crates/sm-ui/src/win32.rs` + `win32/{monitor,util}.rs`：单实例命名互斥锁、
    按标题唤回窗口、窗口几何观测与应用、多显示器工作区与主显示器回退。
  - `crates/sm-ui/src/window_host.rs` + `window_host/{state,persist,tests}.rs`：
    单实例、托盘事件、窗口状态恢复（可见性判定 / 越界回退 / 最大化保留）、
    500ms 防抖落盘、关闭先落盘后隐藏到托盘、退出前同步落盘；含 4 例纯逻辑单测。
  - `crates/sm-ui/src/tray.rs`：托盘图标 / 菜单（打开 / 退出）/ 左键唤回；
    三语文案 `tray.open` / `tray.quit` / `tray.tooltip` 已入 `i18n/table.rs`。
  - `crates/sm-ui/src/{main,app,app/message,app/update}.rs`：窗口标题带版本号
    （`SysMaster-Pro vX.Y.Z`）、窗口图标与最小尺寸、关闭请求拦截、窗口事件与
    托盘轮询订阅、语言切换刷新托盘菜单文案。
- **已完成并验证**：
  - 五项 Node 门禁全绿（本轮实测）：版本一致性 **56/56 = v1.8.225**；200 行
    门禁扫描 109 个源码文件 0 超限；文档契约 13/13 + L2 7/7；i18n 127 词条 /
    124 引用 key 全部已登记；语义 ID 校验通过。
  - `cargo metadata --offline` 成功（依赖解析与 `Cargo.lock` 更新通过）。
- **待 CI 验证（不可视为通过）**：
  - `cargo fmt --all --check`、`cargo clippy -p sm-ui --all-targets -D warnings`、
    `cargo build -p sm-ui --locked`、`cargo test -p sm-ui --locked`。
  - 托盘 / 单实例 / 窗口状态 GUI 行为冒烟。

## 3. 下一步

1. 推送后查看 CI：`sm-ui (Iced) gates` 及相关 job 是否全绿；若失败按日志修复
   （重点：`iced` 与 `windows 0.62` / `tray-icon 0.27` 的 API 兼容、`build.rs`
   资源脚本语法、clippy `-D warnings`）。
2. PR-02 CI 通过后：把 `docs/tasks.md` 中 `PR-02` 的 🟡 改为 ✅ 并迁入
   `docs/tasks-done.md`，回填 CI run 编号，再继续 `PR-03`（CI 构建与 artifact
   切换，依赖 PR-02）。
3. `RELEASE_READY` 保持 `none`；G-1 / G-3 / G-5 / G-7 未解，不得发版。

## 4. 已知坑与限制

- **本机 Rust 工具链不可链接**：`cargo.exe` 1.99.0 存在，但本机缺 x64 Windows
  SDK 导入库，链接阶段报 `link: extra operand ...rcgu.o`；Rust 编译 / clippy /
  test / GUI 冒烟只能以 CI 为准，禁止用 Node 门禁冒充 Rust 门禁通过。
- **依赖更新**：`Cargo.lock` 只能用 `cargo metadata --offline` 或 CI 更新；离线
  更新会新增 `crossbeam-channel` / `embed-resource` / `muda` / `tray-icon` /
  `winreg` / `png` 等包并升级 `toml` 系列。
- **`tray-icon` 平台限制**：`TrayIcon` 非 `Send`，只能存主线程 `thread_local!`；
  托盘事件在消息泵线程 → 全局队列 → 150ms 主线程轮询。
- **Rust 单文件 ≤200 行**：`scripts/check_large_files.mjs` 扫描 `crates/` 全部
  `.rs`；新增宿主代码已按职责拆分（最大 `window_host.rs` 193 行）。
- **用户可见文案三语齐全**：新增 key 必须在 `crates/sm-ui/src/i18n/table.rs`
  登记且被 `check_i18n_parity.mjs` 校验。
- **临时文件**：一律写 `.tmp/`（已 gitignore），会话结束清理本轮产物。
