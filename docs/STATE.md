# SysMaster-Pro 项目状态（STATE）

**文档版本**: 1.8.225
**更新日期**: 2026-12-21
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

## 2. 当前进度（最新：第 97 轮 · 2026-12-21）

- **审查报告**：`reports/code-review-2026-12-21.md`。通用 code-reviewer 脚本不支持 Rust（扫描 0 文件），已改用人工静态审查、Win32 签名核对和门禁；不得引用其“0 问题”结果。
- **已落盘（均待 CI）**：CI / Release 切至 `sm-ui.exe` 并加启动冒烟；覆盖率必需 job；`native` 默认开启；`--elevated` 子进程、一次性文件握手、`runas`、五类白名单分发与服务启动类型修改；诊断导出、大文件取消语义、token 脱敏与防克隆；10 屏视图 / 导航、并发配置写、握手与参数回归。
- **本机已验证**：固定 MSVC 工具链 fmt 通过；版本一致性 56/56；200 行门禁 118 文件无超限；文档契约 13/13 + L2 7/7；i18n 130 词条 / 123 引用 key；语义 ID、YAML、`git diff --check` 通过。
- **本机未执行**：clippy / build / test / 覆盖率 / GUI / UAC。MSVC 无 `link.exe`，GNU 无 `dlltool.exe`，SDK 缺 x64 `kernel32.lib`；不得以 Node 门禁替代 Rust 运行证据。
- **任务口径**：PR-02~04、PR-08~10、PR-13~15、PR-27、PR-29、PR-32 保持 🟡；PR-11 实机、PR-16 证书、PR-17 安装器、PR-28 更新器、PR-29 性能阈值、PR-31 清理、PR-33 发版仍未完成。

## 3. 下一步

1. 推送后查看 `windows-latest` CI：先修新增 Win32 API / 服务 / 握手 / 工作流的编译错误，再确认五 job 全绿与真实覆盖率。
2. 取得 run 编号与日志后再把对应 🟡 转 ✅；PR-11 需人工 / CI 手动作业验证真实 UAC，禁止在无人自动化中执行提权写操作。
3. PR-13~15 未达 DoD 前不得关闭 G-5；PR-16 证书未就绪前不得关闭 G-7。
4. `RELEASE_READY` 保持 `none`；G-1 / G-3 / G-5 / G-7 未解，不得发版或切 v2.0.0。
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
