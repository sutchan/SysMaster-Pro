# 安装部署指南

**文档版本**: 1.8.220
**更新日期**: 2026-11-30
**作者**: Sut
**对应应用版本**: 1.8.220

## 1. 环境依赖清单

| 依赖 | 版本 / 要求 | 用途 | 来源 |
|------|-------------|------|------|
| 操作系统 | Windows 10 / 11，64 位 | 唯一支持平台 | `README.md` 系统要求 |
| 硬件 | ≥4 GB RAM、≥100 MB 磁盘、SSE2 x64 | 运行与构建基线 | `README.md` |
| Rust | stable-msvc，`rust-version = "1.99"`；`rust-toolchain.toml` 锁 stable | 编译全部 crate | `Cargo.toml:26` |
| MSVC 链接器 | Visual Studio 2022 生成工具 + Windows SDK（`link.exe` / `kernel32.lib`） | 原生链接，**必需** | `CONTRIBUTING.md §2` |
| Node.js | 仅运行 `scripts/*.mjs` 门禁脚本（零依赖） | 版本 / 行数检查；非运行时依赖 | `docs/build/ci-cd.md` |
| WebView2 | 仅 `src-tauri` 过渡宿主需要 | Tauri IPC 宿主 | `src-tauri/Cargo.toml` |
| cargo-deny | 0.20.2（CI 下载并校验 SHA256） | 许可 / ban / source 审计 | `.github/workflows/build.yml` |

> 当前为开发 WIP：**无可用安装包**；用户需从源码构建，或等待 G-1~G-8 发布准入达标。

## 2. 配置步骤

1. **获取源码**：`git clone <repo> && cd SysMaster-Pro`。
2. **工具链**：安装 rustup stable-x86_64-pc-windows-msvc 与 VS2022 生成工具；`rustc -V` 确认 ≥1.99。
3. **feature 选择**：
   - 纯库开发/门禁：默认（`native` 关闭），`cargo check` / `clippy` 不依赖 `windows-rs`；
   - UI / 宿主：显式 `native`（`sm-ui` 与 `src-tauri` 开启）；宿主另需 `custom-protocol`。
4. **用户数据路径**（自动创建，勿手改）：`%USERPROFILE%\Documents\sysmaster_prefs.json`（界面偏好，默认 `mode=simple` / `theme=dark` / `language=zh-CN`）与 `window_state.json`（窗口状态，宿主 500 ms 防抖落盘）。
5. **环境变量**：`USERPROFILE`（上述路径）；`TEMP` / `WINDIR` / `SYSTEMDRIVE` 用于清理白名单与路径校验，缺失时 fail-closed，不猜测路径。

## 3. 多环境部署方案

| 环境 | 构建 / 运行 | 依赖范围 | 验证 |
|------|-------------|----------|------|
| 本地开发（库） | `cargo check --workspace --exclude sm-ui --locked` | 无 MSVC 亦可做静态检查（受限沙箱用 `--offline`） | `cargo fmt --all --check` |
| 本地开发（UI） | `cargo run -p sm-ui --locked` | MSVC + native | 启动 10 屏、切换语言 |
| 过渡宿主 | `cd src-tauri; cargo build --release --features custom-protocol --locked` | WebView2 + MSVC | 托盘 / 单实例 / 窗口状态恢复 |
| CI（rust job） | fmt / clippy / build / test / cargo-deny | windows-latest，35 min | 见 `build.yml` L77-174 |
| CI（sm-ui job） | fmt / clippy / build / test `-p sm-ui` | windows-latest，60 min | 见 `build.yml` L189-217 |
| 发布预览 | `release.yml` 构建 `src-tauri` → zip + SHA256 | 需 `RELEASE_READY` 置位 | 当前 `none`，跳过发布 |

## 4. 验证方法

```powershell
cargo fmt --all --check
cargo clippy --workspace --all-targets --exclude sm-ui -- -D warnings
cargo test --workspace --all-features --locked --exclude sm-ui
cargo-deny check
node scripts/check_version_consistency.mjs
node scripts/check_large_files.mjs
cd src-tauri; cargo build --release --features custom-protocol --locked; cd ..
cargo run -p sm-ui --locked
```

**预期结果**：门禁脚本输出「版本一致性: 通过 — 10/10」「✓ 无超长文件」；`sm-ui` 启动后 10 屏可导航，三语切换一致，偏好文件在 `%USERPROFILE%\Documents` 生成。

**已知阻塞**：本机缺 MSVC 链接器时不得声称 UI 已编译通过；受限环境只能做 `cargo check --workspace --exclude sm-ui --locked --offline`。发布链路产物错配见 [`../tasks.md`](../tasks.md) §A.1 G-1。

## 5. 相关文档

- 首次启动、偏好设置与 10 屏操作：[`05-user-guide.md`](05-user-guide.md)
- 构建失败、指标「未接入」、CI 门禁等故障：[`06-faq.md`](06-faq.md)（Q1~Q3、Q11~Q13）
- 功能边界与命令清单：[`03-features.md`](03-features.md)
- 改进计划与发布准入差距：[`07-optimization.md`](07-optimization.md)、[`../tasks.md`](../tasks.md) §A.1
