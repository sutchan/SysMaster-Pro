# SysMaster-Pro 项目状态（STATE）

**文档版本**: 1.8.225
**更新日期**: 2027-01-02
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

## 2. 当前进度（最新：第 98 轮 · 2027-01-02 · CI 四门禁全绿）

- **CI 结论（实证）**：run `53288238132`（head `011c0392`）= **成功**（`750679dc` 首次全绿），四个 job 全绿：
  `Rust gates` / `sm-ui (Iced) gates` / `Build Windows app`（`sm-ui.exe` 启动冒烟）/
  `Coverage (80% lines)`。`Auto release` 因 `RELEASE_READY=none` 按设计跳过发布。
- **覆盖率**：`coverage-lcov` artifact 实测 **4909/5867 = 83.7% 行覆盖**（起于本轮
  `4386c371` 时的 66.5%），80% 门禁首次转绿；缺口主补在 `sm-sys`（进程 / 注册表读写 /
  服务 / 大文件 / 启动项四源）、`sm-elevate`（握手 / 参数校验）、`sm-ui`（主题、托盘、
  10 屏状态与格式化、窗口宿主）、`sm-core`（原子写、prefs 并发）。
- **本轮修掉的真实缺陷（非测试问题）**：
  1. `winit` 建窗崩溃 `OleInitialize failed: RPC_E_CHANGED_MODE`：`startup/scheduled.rs`
     在 UI 主线程 `CoInitializeEx(MTA)`，把主线程绑成 MTA；改 `with_com_thread` 把 COM
     调用挪到 `sm-com` 线程。
  2. 服务源自启项从未被枚举：旧代码读 `SYSTEM\CurrentVersion\Services`（该键在 Windows
     上不存在，`reg query` 直接报错）；改 `SYSTEM\CurrentControlSet\Services` 并按
     `Type` 位只收 Win32 服务。
  3. `focus_window_by_title("")` 返回 true：`FindWindowW` 空标题会命中任意无标题窗口，
     二次启动可能唤回错误窗口；加空标题前置守卫。
  4. `prefs` 并发保存用例在插桩下超时 panic：改为「任何写入失败都不得留下半截 JSON」，
     容忍锁等待超时，仍逐轮校验可解析。
- **依赖安全**：`zbus` 5.19.3（修 `RUSTSEC-2026-0752` D-Bus 死锁，根 `Cargo.lock` 与
  `src-tauri/Cargo.lock` **各升一次**——宿主是独立 workspace），`async-executor` 1.14.1、
  `owned_ttf_parser` 0.25.3 脱离 yanked。
- **本机已验证**：`cargo fmt`；200 行门禁 142 文件无超限；版本一致性、文档契约、i18n
  parity、语义 ID 全绿；`cargo clippy --workspace --all-features --all-targets -D warnings`
  通过（`sm-ui` 需 `SM_UI_SKIP_RESOURCE=1`）。
- **本机仍不可跑测试**：无 `dlltool.exe` / x64 SDK 导入库，`cargo test` 链接失败 ⇒
  测试与覆盖率只认 CI 证据。
- **屏级冒烟**：`scripts/smoke_sm_ui.ps1` 在原有「建窗 + 版本资源」之上新增 **12×Ctrl+Tab 逐屏导航**（覆盖简单版 6 屏 / 专家版 10 屏两套屏位并回绕）与 `WM_NULL` 响应性断言，任一屏切换崩溃或窗口卡死即 fail；CI 实测输出 `PASS: screen navigation smoke (12 x Ctrl+Tab), window responsive.`。**口径更正**：该冒烟只证「连按 12 次不崩溃 + 窗口仍响应」，**不证画面确实换屏**——同一脚本里的抓图证据显示签名恒定。仍不能断言屏内容正确渲染，故 G-5 不转 ✅。
- **偶发失败修正**：`startup/registry::tests` 的「需能写入 HKCU Run」前置偶发失败（同 crate 并发用例同时增删 Run 值），改为重试 5 次并在最终失败时带 Win32 错误码，不再只剩一句无信息断言。
- **安装 / 卸载 / 回滚（G-7 第一步）**：新增 `scripts/install_sm_ui.ps1`、`scripts/uninstall_sm_ui.ps1` 与 `scripts/smoke_install_cycle.ps1`，全部只写 HKCU 与用户目录（不申请管理员、不写系统服务）：安装落 `sm-ui.exe` + `install.json`（版本 / SHA256 / 安装时间）+ `uninstall.ps1` + 开始菜单快捷方式 + `HKCU\...\Uninstall\SysMaster-Pro` 卸载项；升级时旧构建备份为 `sm-ui.exe.prev`，`-Rollback` 单步回滚；卸载幂等并默认保留用户数据，`-PurgeUserData` 才清。run `53280831618` 实测全链路通过：`PASS: install lifecycle smoke (install/upgrade/rollback/uninstall/purge), version 1.8.225.`。release zip 同步附带两个脚本。缺 Authenticode 签名与系统级安装器，G-7 仍 🟡。
- **提权入口失败路径（G-3 补强）**：新增 `scripts/smoke_cli_contract.ps1`，在 CI 直接跑真 exe 断言三条拒绝路径均 **exit 1 + 落盘真实原因**（非白名单操作 / 握手文件缺失 / 多余参数），并断言单实例下第二个进程唤回首启后以 0 退出、首启仍存活（run `53284659189` 实测通过）。UAC 弹窗的成功与取消两条路径仍需人工实机，故 G-3 仍 🟡。
- **屏渲染冒烟（G-5 补强）**：新增 `scripts/smoke_screen_render.ps1`，用 `GetWindowDC` + `BitBlt`
  抓窗口像素（8px 步长采样，不依赖桌面合成、被遮挡也有效），门禁口径写死为**非空白**
  （颜色数 ≥ 4 且主色占比 ≤ 0.98）；CI run `53293893883` 实测 `228 色 / 主色 0.9084`
  连续 4 次抓图通过。
- **合成按键在无人值守会话失效（已定性，不再是「待查」）**：切屏后「画面必须变化」**不作为门禁**。
  三条注入路径全部实测无效——`PostMessage(WM_KEYDOWN/UP)`、`keybd_event` 合成真实按键、
  点击标题栏激活窗口后再发键——四次抓图签名恒定。**没人能证明按键到了 iced 的键盘订阅**，
  因此把「画面变化」当门禁等于在断言 runner 环境而不是产品，且会诱导后来者放宽阈值。
  按键→导航映射改由 `crates/sm-ui/src/app/keyboard/tests.rs` 单测钉死 5 例：Ctrl+→ / Ctrl+← /
  Ctrl+Tab / Ctrl+Shift+Tab 各得 `Navigate(±1)`，无 Ctrl 与 `repeat: true` 一律 `Noop`。
- **系统级安装（G-7 第二步）**：`install_sm_ui.ps1` / `uninstall_sm_ui.ps1` 新增 `-Machine`
  （`%ProgramFiles%\SysMaster-Pro` + HKLM 卸载项 + 公共开始菜单），**先判权限再碰路径**：
  非管理员一律 `exit 3` 并说明「未写入任何文件或注册表」，不留半装状态。新增
  `scripts/smoke_install_machine.ps1` 按 runner 实际提权状态**分支断言**并打印走了哪条路径
  （未提权验 fail-closed 且 Program Files / HKLM 零残留；已提权验
  install → HKLM 项 + 清单 `scope=machine` → uninstall → 幂等复卸）。本机（提权会话）实测全链路
  通过，`Program Files` / HKLM / 公共开始菜单三处均无残留。
- **顺带修真实缺陷**：`-PurgeUserData` 原先删「安装目录的父目录」，系统级安装时那是
  `Program Files`，自定义 `InstallRoot` 时更可能误删无关目录。现改为显式 `UserDataRoot`
  （默认 `%LOCALAPPDATA%\SysMaster-Pro`，仅测试指向沙箱）。- **屏内容深链证据（G-5 补强）**：`sm-ui.exe --screen=<id>` 深链启动（`Screen::from_id` 与
  `id()` 互逆，未知 id fail-closed 退出 2；专家屏自动切专家模式）。`scripts/smoke_screen_deeplink.ps1`
  默认逐屏启动全部 10 屏并抓像素，断言每屏非空白**且任意两屏签名不同**（run `53305071527` / head `20c796bf`：10 屏 228 / 283 / 205 / 172 / 172 / 199 / 272 / 265 / 275 / 247 色，签名两两不同）——
  这是绕开按键注入的屏级内容证据（不同屏 ⇒ 不同像素），文案 / 布局正确性仍未断言。
- **维护锁用例竞态（真实缺陷）**：`sm-app collection::tests::maintenance_refuses_reentrance_while_locked`
  曾偶发 panic——同 crate 的 poison 恢复用例故意让持锁线程 panic，锁被污染后本用例
  `lock().expect("前置：应能持锁")` 直接炸，**把别的用例的故意行为记成自己的失败**。现改为
  `unwrap_or_else(|e| e.into_inner())` 自解中毒，并把 poison 用例的动作从 `clean_junk`（真扫临时目录）
  换成轻量 `trim_memory`，避免 CI 上制造无谓的长耗时与副作用。
- **任务口径**：G-1（发布产物 = 主线 `sm-ui` 且可启动）本轮凭 CI 构建 + 冒烟实证转 ✅；
  G-5 覆盖率部分达成（门禁已强制且 83.7% 通过），屏级 GUI 回归仍缺，保持 🟡；
  G-3 仍 🟡（提权链路代码 + 单测齐备，UAC 实机未验证）；G-7 不变（签名 / 安装器）。

## 3. 下一步

1. G-3：在无人值守环境中不得执行提权写操作；需人工/CI 手动作业验证真实 UAC 拒绝与
   成功两条路径后转 ✅。
2. G-5：补屏级 GUI 冒烟（起窗 + 遍历 10 屏）或 E2E，覆盖率门槛维持 80% 不放松。
3. G-7：Authenticode 证书、安装器 / 卸载项、版本资源、崩溃处理仍未开始。
4. G-7 剩余：Authenticode 证书（需外部凭据）、系统级安装器、崩溃处理；`RELEASE_READY` 保持 `none`，G-3 / G-5 / G-7 未解前不得发版或切 v2.0.0。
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
