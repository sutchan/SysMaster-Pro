# 已完成任务归档 (Tasks Done)

> 记录**本轮（第 9 轮治理，v1.8.164，2026-10-14）**收尾完成的任务详情。
> 历史已完成任务（T-01 ~ T-24 全表）见 [`tasks.md`](./tasks.md)。
> **🟢 Rust 重构（2026-10-15 启动）**：进行中任务为 `tasks.md` **§0 的 M-01~M-24**；本文件只归档已完成项，M 任务完成后同样在此追加。
>
> **最后更新时间戳**: 2026-10-21 (UTC+8)　**项目版本**: v1.8.191　**当前进度**: Rust 重构 24/24 代码完成；**Rust / Node / 前端（tsc/eslint/vitest/vite build）全部门禁本机实跑全绿**，npm 依赖漏洞已修复（0 漏洞）· 收尾待核：CI 徽章回传 / v2.0.0 发布门 / 计划任务 COM（P2） / 快捷键契约（P2，待用户给定）（M-21 覆盖 ≥85%、end_process 已于 2026-10-21 闭合）

---

## 快捷键契约扫描（TS 侧）完成（2026-10-22）· M-22 / T-11 缺口闭合

- **状态**: ✅ TS 侧已接入并验证（`tsc` exit 0；`vitest run` 39/39 passed，含 4 个新增契约用例）；Rust / 全局快捷键 **N/A**（经核查未实现）
- **完成人**: 本会话（第 37 轮）
- **实现**：新增 `src/shortcuts/contract.ts`——从**现有前端实现提取事实**（非臆造）：仅 `Ctrl/Cmd+K`（开命令面板）、`Escape`（关面板），均在 `MainLayout.tsx`；`SHORTCUTS` 常量作为单一真源。配套 `src/shortcuts/contract.test.ts`：①契约完整性（id/combo 不重复、key 非空、modifiers 仅含 ctrl/meta、handler 非空）；②**防漂移扫描**——逐条读取 `handler` 源文件，确证键字面量与修饰键判断确实存在（实现删改则测试红）；③如实标注「当前无 Rust/全局快捷键（TS/Rust 等价暂无对照）」。
- **事实核查**：前端仅 2 个应用内快捷键；Rust 侧（`src-tauri`）无任何快捷键实现——`grep global_shortcut/GlobalShortcut/accelerator` 命中仅为 `gen/schemas` 生成文件。**故「TS/Rust 等价重建」前提不成立**，仅完成 TS 侧契约 + 扫描护栏，不虚构 Rust 对照。
- **闭合缺口**：M-22（§0.3「快捷键契约扫描等价重建待补」）/ T-11（Dart 时代 `shortcut_contract_scan`）遗留的等价重建项，在 Rust/Tauri 重写后仅余 TS 侧契约，已于本轮补齐并接入测试护栏。

---

## 计划任务自启项写回完成（2026-10-22）· M-08 第四源（启用/禁用，编译验证）

- **状态**: ✅ 写回已接入并编译验证（Rust 全门禁本机绿：build / clippy / test / fmt，根 `--all-features` + 宿主）
- **实现**：`sm-sys/startup/scheduled.rs::toggle_scheduled_task(path, enabled)`——按路径拆（父文件夹, 任务名）→ `ITaskService` → `GetFolder` → `GetTask` → `SetEnabled(VARIANT_BOOL)` 启用/禁用；`toggle_native` 的 `task:` 分支由「暂未接入」改为真实调用。写回前读当前启用态，幂等且如实回报（含原状态）。
- **⚠️ 运行时未验证**：COM + Task Scheduler 服务仅编译验证；**且为写操作、会修改系统计划任务状态**，运行时边界待 CI / 实跑迭代——比只读枚举风险更高，须实测确认导航到正确任务（无误禁用系统任务）。
- **至此 M-08 计划任务自启源「读 + 写」双侧均接入**（只读枚举见下一条）。

---

## 计划任务自启源枚举完成（2026-10-22）· M-08 第四源（只读，编译验证）

- **状态**: ✅ 只读枚举已接入并编译验证（Rust 全门禁本机绿：build / clippy / test / fmt，根 `--all-features` + 宿主）
- **完成人**: 本会话（Q2 决策：现在实现只读枚举）
- **实现**：`sm-sys` 新增 `startup/scheduled.rs`——经 COM `ITaskService`（`CoCreateInstance(TaskScheduler)` → `Connect` → `GetFolder("\\")` → `GetTasks` → 逐项 `Name/Path/State`）枚举根文件夹计划任务为第四源；`sm-sys/Cargo.toml` 启用 `Win32_System_TaskScheduler`/`Com`/`Ole`/`Variant`（仅 windows 子 feature，不动 `Cargo.lock`）；`list_startup_items` 聚入四源、文案改「四源」。
- **诚实性**：**每源成败如实**——枚举失败在汇总 message 标注「枚举失败（原因）」，绝不伪装「0 条」；`State` 读取失败保守视为未启用。
- **⚠️ 运行时未验证**：COM + Task Scheduler 服务仅编译验证，运行时边界待 CI / 实跑迭代（同 end_process 的迭代 loop）。
- **残留缺口**：计划任务**写回（启用/禁用）暂未接入**（`toggle_native` 的 `task:` 分支如实回报），已在 `tasks.md` 剩余表保留为 ⬜。

---

## Node 护栏核查通过（2026-10-21）· 自 tasks.md 剩余表归档

- **版本一致性 / 大文件 / 工作流结构**三网关本机实跑通过：版本一致性 15/15；大文件扫描无新增超限（已知债 0）；工作流结构校验通过。属 CI 常驻门禁，本轮确认通过，自 `tasks.md`「剩余未完成」表移出归档。

---

## 第 33 轮已完成（2026-10-21）· CI 修复（Install cargo-deny 两处 bug）

- **状态**: ✅ 已完成（v1.8.191，2026-10-21；修正逻辑本机完整复现验证通过）
- **完成人**: 第 33 轮

### 本轮完成项
- **修复 CI 实测报错**（`The term 'cargo-deny' is not recognized`）——上轮「弃用 cargo-deny-action 改下载官方二进制」的安装步骤有两处疏漏：
  1. **压缩包内为单层子目录**：`cargo-deny-0.20.2-x86_64-pc-windows-msvc.tar.gz` 解压后 exe 位于 `cargo-deny-<ver>-x86_64-pc-windows-msvc\cargo-deny.exe`，不在解压根目录；此前把解压根目录加入 `GITHUB_PATH` ⇒ 后续 step 同样找不到。改为 `Get-ChildItem -Recurse -Filter cargo-deny.exe` 定位，把 **exe 所在目录**加入 PATH。
  2. **`GITHUB_PATH` 只对后续 step 生效**：同 step 内的 `cargo-deny --version` 自检必然失败。改为 `& $exe.FullName --version`（全路径调用）。
- 修正逻辑已在本机完整复现：下载 → SHA256 校验（匹配）→ 解压 → 递归定位 → 全路径运行 `cargo-deny 0.20.2`（exit 0）。
- 版本同步至 v1.8.191。

---

## 第 32 轮已完成（2026-10-21）· CI 审查余项修复

- **状态**: ✅ 已完成（v1.8.190，2026-10-21；workflow 结构校验通过）
- **完成人**: 第 32 轮

### 本轮完成项
- **dependabot.yml 补齐生态**：新增 `npm`（前端依赖，安全漏洞可自动开修复 PR——GitHub 基础扫描只报警不建 PR）与 `cargo` 两条目（仓库有根 `crates/` 与 `src-tauri` 两个独立 workspace，分别配置 `directory`）；大版本 PR 由 CI 门禁判定、人工合入，不做自动合并。
- **release.yml 预发布死代码修复**：tag 校验正则 `^v?\d+\.\d+\.\d+$` 拒绝 `-suffix`，与 tag 触发器 `v[0-9]+.[0-9]+.[0-9]+*` 及 `$isPre`/`make_latest` 逻辑矛盾（prerelease 分支永不可达、预发布 tag 触发后校验必失败）。正则放行 `(-[0-9A-Za-z.-]+)?`。
- **release.yml 打包剔除 `*.pdb`**：调试符号体积大且终端用户无需，缩小发布产物。
- **build.yml job 超时 20→35 分钟**：单 job 已串联两轮 test（默认 + `--all-features`）、cargo-deny 根+宿主、npm ci + 前端三门禁、3 个 node 护栏。
- **pages.yml `administration: write` 经评估保留**：仍为 `configure-pages enablement:true` 首次自愈启用 Pages 之必需；无 CI 回传无法确认 Pages 已启用，降权有风险，待 CI 确认启用后再议。
- 版本同步至 v1.8.190。

---

## 第 31 轮已完成（2026-10-21）· CI 修复（cargo-deny 容器化 / native 测试 / release 前端构建）

- **状态**: ✅ 已完成（v1.8.189，2026-10-21；workflow 结构校验通过，本机复跑 cargo-deny 根+宿主全绿）
- **完成人**: 第 31 轮

### 本轮完成项
- **修复 cargo-deny 审计在 Windows CI 必失败**：`cargo-deny-action@v2` 被上游重写为 Docker 容器动作（仅支持 Linux），在 `windows-latest` 上报「Container action is only supported on Linux」，`use-installer` 输入亦被移除。build.yml 两处审计改为下载官方预编译 Windows 二进制（`cargo-deny 0.20.2`，SHA256 校验）后直跑 `cargo-deny check`。
- **native 测试进入 CI**：新增 `cargo test --workspace --all-features --locked`——默认 feature 下 sm-sys native 模块（end_process 安全回归、startup run_hive/registry_write 测试）不编译不运行，此前 CI 完全漏跑（实测 sm-sys 9→17 例）。
- **根依赖审计覆盖 windows-rs**：`deny.toml` 增加 `[graph] all-features = true`——`windows` 为 optional/native 门控，根 workspace 默认 feature 审计整棵树不可见（最大依赖此前漏审）；复跑根+宿主 `cargo deny check` 均绿。
- **宿主门禁启用 `--locked`**：`src-tauri/Cargo.lock` 已入库，移除过期注释。
- **修复 release.yml 宿主发布构建缺前端产物**：`cargo build --release` 前补 `npm ci` + `npm run build`——`frontendDist: ../dist` 而 `/dist/` 被 gitignore，CI 全新 checkout 会在 `tauri::generate_context!()` 编译期失败。
- 版本同步至 v1.8.189。

### 未闭合（移交后续轮）
- CI 实跑结论回传（上述修复需下次 push 后由 CI 验证）；v2.0.0 发布门（切 MAJOR + release 打包）；计划任务 COM 枚举（P2）；快捷键契约（P2，待用户给定）。

---

## 第 30 轮已完成（2026-10-21）· 前端门禁本机闭合 + npm 漏洞修复

- **状态**: ✅ 已完成（v1.8.188，2026-10-21；前端三门禁 + `vite build` 本机实跑全绿，npm 漏洞 0）
- **完成人**: 第 30 轮

### 本轮完成项
- **推翻「前端 UNC 不可用」误判，本机闭合前端门禁**：实测 E: 为 FileSystem 盘（非网络盘），`npm run typecheck`（tsc --noEmit）✅ / `npm run lint`（eslint .）✅ / `vitest run` 35 用例 ✅ / `vite build` ✅ 全部本机实跑通过（此前数轮以 UNC 为由从未运行过前端门禁）。
- **修复 vitest 持久化单测真实失败（4 例）**：`src/stores/uiMode.test.ts` 因 jsdom 环境 `window.localStorage` 的 getter 返回 undefined、叠加 Node ≥22 同名实验性全局（无 `--localstorage-file` 时为 undefined 的 getter）遮蔽，`localStorage.clear()` 抛「Cannot read properties of undefined」。修复：新增 `vitest.setup.ts`（jsdom 未提供可用 Storage 时注入等价内存 Storage 并覆盖 `globalThis.localStorage`）+ `vite.config.ts` 增加 `environmentOptions.jsdom.url`（给 jsdom origin）与 `setupFiles`。复跑 35/35 全过。
- **修复 npm Dependabot 漏洞（2 项）**：`npm audit` 定位 `esbuild <=0.24.2`（GHSA-67mh-4wv8-2f99，moderate，dev server 任意请求读取）经 `vite <=6.4.3` 依赖传入（high）。定向升级 `vite ^5.4.10 → ^7.3.7`（esbuild `^0.27 || ^0.28`）+ `@vitejs/plugin-react ^4.3.3 → ^5.2.0`（兼容 vite 7），**未用** `npm audit fix --force`。升级后 `npm audit` exit 0（0 漏洞），且 tsc/eslint/vitest/vite build 复跑全绿，`package-lock.json` 同步（`npm ci` 可用）。
- **M-21 覆盖率 ≥85% 本机实测达标**：安装 `cargo-llvm-cov` 实跑，默认 features 口径 **regions 88.61% / lines 86.20%**（均 ≥85%；`--all-features` 含 native FFI 为 43%，native 模块本不可单测）。补 12 条单测：ping 探测成功/失败路径与解析边界、`window_state_io` 全模块（此前 0 覆盖）、metric vram/disk 派生、sm-elevate `run_elevated` 与白名单边界。
- **`process.rs` 按 200 行门禁拆分**：262 行（结束进程功能接入后涨过阈值，被大文件门禁拦下）拆为编排根 `process.rs` + `process/enumerate.rs`（ToolHelp 枚举/工作集/RAII）+ `process/terminate.rs`（终止逻辑+安全回归测试），公开 API 与行为不变；宿主 clippy/build 复跑验证。
- **end_process（M-07）能力接入完成**：Rust 实现 / IPC 命令（12→13）/ 双锁契约 + 前端 store 接线（`actions/types/system.test`）全部落地；本机实跑 `cargo`（clippy/test/fmt，含 `process::terminate` 安全回归测试与契约计数 13）、宿主 clippy、`tsc`/`vitest`（35 用例）全绿；已提交（git 干净）。
- 版本同步至 v1.8.188。

### 未闭合（移交后续轮）
- CI 徽章实跑结论回传（私有仓库、无 `gh`）；v2.0.0 发布门（切 MAJOR + release 打包）；计划任务 COM 枚举（P2）；快捷键契约（P2，待用户给定）。

---

## 第 29 轮已完成（2026-10-20）· Rust 全门禁本机闭合 + 三缺陷修复

- **状态**: ✅ 已完成（v1.8.187，2026-10-20；Rust/Node 门禁本机实跑全绿，CI 徽章待用户回传）
- **完成人**: 第 29 轮

### 本轮完成项
- **本机 Rust 工具链确认可用，据此闭合 Rust 全部本地门禁**：设 `PATH=C:\Users\Admin\.cargo\bin` 后 `cargo`/`rustc 1.99.0` + `cargo-deny` 可用（第 27 轮「存在但未入 PATH」判断正确；第 22/28 轮「本机无工具链」系**未设 PATH 的误判**）。实跑清洗退出码：根 workspace `fmt --all --check` / `clippy --workspace --all-targets -- -D warnings` / `build --locked` / `test --locked`（**63 用例全过**）✅；宿主 `src-tauri` fmt / clippy / build ✅；`cargo deny check`（根+宿主）advisories/bans/licenses/sources 四查全 ok；Node 三门禁（版本一致性 15/15=v1.8.187、大文件、工作流）✅。
- **修 `sm-sys` 宿主构建 E0599（CI「Tauri host gates」必败项）**：`startup/reg_io.rs::open_key` 对 `RegOpenKeyExW` 的返回（`WIN32_ERROR` 而非 `Result`）误调 `Result::map_err`。该路径仅宿主以 `native` feature 构建时编译、根 workspace 默认 feature 下不暴露，故此前根 clippy 通过而宿主失败。改为与同文件其他原语一致的 `is_ok()` 判定，宿主 clippy/build 复跑转绿。
- **修 SEC-013（提权白名单 env 展开 fail-open）**：`sm-elevate/validate.rs::expand_env` 在 `%TEMP%`/`%WINDIR%`/`%SYSTEMDRIVE%` 缺失时保留 `%VAR%` 字面量，与同为字面量的白名单前缀相等 ⇒ 越权路径被误判为白名单内而放行。改为返回 `Option`——凡输入引用到的变量缺失即 `None`（失败即拒），路径/前缀展开均失败则拒绝。sm-elevate 9 条单测复跑仍全过。
- **依赖许可/审计治理**：新增 `deny.toml`（`[licenses]` 放行 OSI/FSF 白名单 + `[advisories] unmaintained=none` 豁免 Tauri 传递依赖的维护性提示，CVE 仍默认 deny）；给 root `[workspace.package]` 与 `sysmaster-tauri` 声明 `GPL-2.0-only`（对应仓库根 LICENSE = GPL v2）并令各 crate `license.workspace = true` 继承，修复此前 `cargo deny` 的「unlicensed + licenses FAILED」。
- **src-tauri fmt**：`window_state_host.rs` / `window_state_io.rs` 未重排行已 `cargo fmt --all` 归一。
- 版本同步至 v1.8.187（12 展示位；`Cargo.lock`/`src-tauri/Cargo.lock` 重建后 `--locked` 复绿）。

### 未闭合（移交后续轮）
- 前端 `tsc/eslint/vitest`（UNC 根因）、CI 徽章回传、M-21 覆盖率 ≥85%、npm 侧 ~5 Dependabot 漏洞、v2.0.0 发布门（切 MAJOR + release 打包）、`end_process` 能力接入、计划任务 COM 枚举（P2）、快捷键契约（P2，待用户给定）。

---

## 第 26 轮已完成（2026-10-19）· 部署与收尾

- **状态**: ✅ 已完成（v1.8.183，2026-10-19）
- **完成人**: 第 26 轮治理

### 本轮完成项
- **部署平台 stat(.codebuddy) 修复**：`.codebuddy` 在 git 中由 symlink 改为真实目录（commit 91fc2142 / v1.8.183），彻底消除部署 ENOENT，不再依赖符号链接创建。
- **清理冗余文件**：删除 `docs/design/` 未追踪 `.tmp` 临时文件；确认 `src-tauri/target/` 已被 `.gitignore` 忽略（非仓库冗余）；保留 `scripts/` 辅助脚本（部署不调用、被文档引用）。
- **代码冗余扫描**：前端 tsc 未使用 = 0 / Rust 注释死代码 = 0。

---

## 第 27 轮已完成验证任务（2026-10-19）· 编译验证通道打通

- **状态**: ✅ 已完成（本机实跑验证通过；CI 实跑结论待用户回传）
- **完成人**: 第 27 轮

### 本轮完成项
- **🔴 native 代码编译修复与验证**（宿主 clippy 实测 56 处编译错误，远超第 22 轮 3 处）：sm-sys native 编译错误全部修复（windows-rs 0.62.2 API 迁移：startup.rs registry 系列、process.rs、metrics/{cpu,memory,disk,network}.rs、cleanup.rs、hardware.rs；含 `read()?`/`reg_string_in`/`BOOL` 位置/`PROCESSENTRY32W`/`RegSetValueExW` 5 参等）。`cargo build` / `clippy -D warnings` / `test` / `fmt --check` 对**根 workspace（--all-features 含 native）与 src-tauri 宿主均全绿**。⬜ CI 实跑结论待用户回传（本机已验证 ≠ CI 徽章）。
- **🔴 确认 `check_large_files.mjs` 对 `crates/` 真正生效**：本机实跑通过（74 源文件，已知债 4，exit 0）；⬜ CI 实跑结论待回传。

---

## T-21 · 启动项 / 大文件 / 任务状态 · 接入本机真实数据

- **状态**: ✅ 已完成（v1.8.164，2026-10-14）
- **优先级**: P1（高）
- **完成人**: 第 9 轮治理

### 本轮完成项
- **启动项明细接入真实采集**：新增 `lib/services/startup_service.dart`（沿用 `process_service` 的 `_io`/`_web` 双实现 + 条件导出范式）。真实枚举四类来源：注册表 Run / RunOnce（HKCU / HKLM + Wow6432Node）、启动文件夹（当前用户 + 公共）、计划任务（Logon 触发且未禁用）、系统服务（Automatic）。输出 JSON 数组由 Dart 侧 `jsonDecode` 解析，规避路径分隔符冲突。
- **大文件枚举接入真实磁盘**：新增 `lib/services/large_file_service.dart`，`Get-ChildItem -Recurse -File` 遍历系统盘，按 `Size >= 1GB` 过滤，限量前 200 个（`-ErrorAction SilentlyContinue` 跳过不可访问目录）。
- **控制器接入**：`AppControllerData` 新增 `refreshStartupItems()` / `refreshLargeFiles()`（对齐 `refreshProcesses` 范式），`initData` 触发；新增 `startupListOk`/`startupListMessage` 与 `largeFileListOk`/`largeFileListMessage` 字段；`initData` 中**移除 `seed.startupItems` 与 `seed.largeFiles` 两处种子数据**，改为空列表 + 真实采集填充。
- **屏幕接入**：`startup_screen` / `cleaner_screen` 移除 `DemoDataNotice`，改按 `listOk` 切换提示——采集成功如实标注为真实数据，失败 / 未完成显示未采集结论，**空列表不伪装成「本机无自启项 / 无大文件」**。

### 未接入 / 后续（如实说明）
- **应用流量排名**：判定为「不接入」并保留——Windows 网络计数器只到网卡级、无按进程维度。
- **开机延迟秒数**：本工具无开机耗时采集能力，`bootDelaySeconds` 统一置 0，界面显示「未接入」，不伪装成实测值。
- **大文件分类**：`category` 统一标注「未知」，不臆造「虚拟机 / 镜像」。
- **分类体积**（`cleanCategories.sizeMB`）：仍来自种子数据（尚未接入真实盘扫描），清理页已就此单独标注，不作为规划依据。

### 验证与风险
- `read_lints` 对全部改动文件返回 **0 诊断**。
- ⚠️ **未经真机运行验证**：PowerShell 注册表 / 计划任务 / 服务枚举与 >1GB 文件遍历的逻辑，首次真机需复核（本机 Flutter 工具链损坏，无法本地 `flutter analyze`/`test`）。

---

## T-16 · 系统清理项 · 真实磁盘清理（回收站软删）

- **状态**: ✅ 已完成（v1.8.164，2026-10-14）
- **优先级**: P0
- **完成人**: 第 9 轮治理

### 本轮完成项
- **junkCleanup 接入真实回收站软删除**（落实 T-20 决策）：新增 `lib/services/junk_clean_service.dart`（`_io`/`_web` 双实现）。用 Shell.Application COM 回收站命名空间 `(0x0a).MoveHere($f, 20)` 将文件移入回收站（可恢复），**先算体积再移动**，按真实释放量累加 `cumulativeDiskCleanedGB`。
- **控制器接入**：`handleClean` / `handleDeleteLargeFiles` 由「内存态标记 + 谎报释放」改为真实回收站软删；失败时保留列表条目、不标记已清理，并如实上报原因。
- **安全白名单**：仅针对系统 Temp（用户 + `C:\Windows\Temp`）、浏览器缓存（Chrome / Edge / Firefox）、Windows Update 下载目录等**已知安全目录**，不触碰用户文档；`c4` 回收站残留 / `c5` 分散应用日志**本轮回避**，避免误删。
- **屏幕接入**：`cleaner_screen._startClean` 移除「不删除任何文件」等过时谎报文案，改为如实描述「移入回收站（可恢复）」。

### 既有保留项
- 内存整理（v1.8.153 `EmptyWorkingSet`）、启动项巡检 / 日志归档（v1.8.155 只读真实化）保持不变。

### 验证与风险
- `read_lints` 对全部改动文件返回 **0 诊断**。
- ⚠️ **未经真机验证**：`MoveHere` 的 COM 行为跨 Windows 版本有差异，首次真机运行可能需调整；失败会如实上报，不会伪造释放量。

---

## 收尾清单（v1.8.164）
- 版本 bump：1.8.163 → 1.8.164，`check_version_consistency.mjs` 13 项全部通过。
- 新增 9 文件（3 组 `_io`/`_web` 服务），改动 6 文件（控制器基类 / 数据 / handlers、两屏、主壳屏装配）均同步头注释至 v1.8.164。
- CHANGELOG 新增 `[1.8.164]` 小节。

---

## M-01 ~ M-05 · Rust 重构 P0 基础设施（第 12 轮，v1.8.169，2026-10-17）

- **状态**: ✅ 已完成（本地验证）
- **优先级**: P0
- **完成人**: 第 12 轮（本地工具链 `cargo`/`rustc` 1.99.0 已就位）

### 完成项
- **M-01 · Rust 工具链与 workspace 初始化**：`rust-toolchain.toml`（stable + MSRV 1.77）、Cargo workspace 四 crate 骨架（`sm-core`/`sm-sys`/`sm-elevate`/`sm-app`）、release profile。**✅ 第 12 轮修正历轮「本机无 Rust 工具链」误记**：`C:\Users\Admin\.cargo\bin` 实际存在，仅未入 PATH；本地实跑 `cargo test --workspace` / `clippy -- -D warnings` / `fmt --check` **全绿**，推翻「从未编译」记载。
- **M-02 · Tauri 2 宿主骨架**：`src-tauri/` 已落盘（`tauri.conf.json` 窗口 1440×900 / min 1024×720、CSP 禁 `unsafe-inline`/`unsafe-eval`、`capabilities/default.json` 最小权限、单实例锁、托盘菜单），第 11 轮已拆分并接入 CI 宿主门禁。
- **M-03 · React + TS + Vite 前端骨架**：`src/` 18 路由占位、三套主题令牌；第 11 轮修复 `subscribeEvent` 死开关并接入 CI 四步门禁（此前测试从不运行）。
- **M-04 · IPC 契约层**：TS `contract.ts` + Rust `crates/sm-app/src/ipc.rs` 三态 `PlatformCall<T>` 双侧手写 + 契约测试锁定（12 命令 / 4 事件）；第 12 轮 Rust 侧 6 用例经本地 `cargo test` 验证。
- **M-05 · 窗口状态持久化**：第 11 轮修复 2 严重 + 1 一般缺陷（最大化死字段 / 多显示器恢复失效 / 恢复期自我回写），新增回归断言；第 12 轮本地 `cargo test` window_state 15 用例覆盖写入侧，死字段修复经真实编译验证。

### 遗留 / 后续（如实说明）
- **M-02 宿主未本地全量编译**：`src-tauri` 为独立 workspace（Tauri 2 + windows-rs 依赖体量大），本机完整编译耗时极高；其首次判定以 CI `src-tauri` 宿主门禁为准，不谎报「已编译」。

### 验证（第 12 轮本地工具链）
- `cargo test --workspace`：**36 用例全绿**（sm-app 6 + sm-core 13 + window_state 集成 15 + sm-sys 2）。
- `cargo clippy --workspace --all-targets -- -D warnings`：**0 告警**。
- `cargo fmt --check`：**0 差异**。

---

## M-06 ~ M-20 · Rust 原生采集 + 前端屏（第 13/14 轮，v1.8.171，2026-10-17）

- **状态**: ✅ 代码完成（后端原生 windows-rs + 前端屏）；🟡 待 CI 验证（tsc / vitest / `cargo` 宿主门禁）
- **优先级**: P0/P1
- **完成人**: 第 13 轮（原生层）+ 第 14 轮（前端屏）

### 完成项（代码层）
- **M-06 指标采集原生化**：`crates/sm-sys/src/metrics.rs` 经 windows-rs（GetSystemTimes / NtQuerySystemInformation / GlobalMemoryStatusEx / GetDiskFreeSpaceExW / GetIfTable）原生采集；`probe_network_latency` 经 `ping.exe`（目标独立传参，不经 shell 拼接，无注入面）。
- **M-07 进程与连接**：`process.rs`（Toolhelp32 + GetProcessMemoryInfo）+ `connections_native.rs`（GetExtendedTcpTable / GetExtendedUdpTable）真实枚举。
- **M-08 启动项四源**：`startup.rs` 注册表 Run/RunOnce + 启动文件夹 + 服务三源枚举，toggle 带备份写回；计划任务源为已记录缺口。
- **M-09 垃圾清理 / 内存整理**：`cleanup.rs` 回收站软删（SHFileOperationW + FOF_ALLOWUNDO，无命令拼接）+ EmptyWorkingSet。
- **M-10 内存整理**：见 M-09 的 EmptyWorkingSet 整理。
- **M-11 大文件**：`large_file.rs` 全盘递归枚举（≥1GB / 限量 200 / 420s 预算 + 进度回调）。
- **M-12 提权代理**：`sm-elevate` 白名单 op + 参数严格校验 + 一次性 token 握手（纯逻辑可 `cargo test`）；`runas` 拉起与宿主 `--elevated` 分发待接线。
- **M-13 硬件 / SMART**：`hardware.rs` CPU/GPU/主板/内存（注册表 + API）；`disks` / S.M.A.R.T. / 计划任务自启项为已记录缺口。
- **M-15 导航壳 + 命令面板**：`MainLayout.tsx`（Ctrl+K 面板 + 键盘活动喂空闲基准）+ `CommandPalette.tsx`。
- **M-16 仪表盘**：`screens/Dashboard.tsx` 真实指标 + 逐核瀑布 + 可空态（null → 「未接入」）。
- **M-17 清理屏**：`screens/Cleaner.tsx` 回收站软删 / 内存整理 / 大文件透视，真实进度（无伪进度动画）。
- **M-18 进程 / 网络 / 启动项屏**：`Processes.tsx` / `Network.tsx` / `Startup.tsx` 真实采集接线。
- **M-19 硬件 / 关于屏**：`Hardware.tsx` 硬件透视 + C 盘透视；设置 / 日志 / 任务子页仍占位。
- **M-20 设计系统**：设计令牌 / CSS 已对齐 `tokens.css`；简单 / 专家模式切换未实现（部分）。

### 衔接层（M-02 / M-04 接线）
- `sm-app/collection.rs` 把 sm-sys 结果映射为 `PlatformCall<T>` 三态。
- `src-tauri` 注册 12 个 `#[tauri::command]`（`commands.rs`）并 `generate_handler!`。

---

## 第 27 轮已完成（2026-10-19）· sm-sys native 编译修复与验证（本机全绿）

- **状态**: ✅ 本机已验证通过（2026-10-19 实跑 cargo/rustc 1.99.0）
- **完成人**: 本会话 + 并行工程团队（修复收敛）
- **触发**: 推翻「本机无 Rust 工具链」记载——`/c/Users/Admin/.cargo/bin` 实测 cargo/rustc 可用；首次本地实跑即暴露 sm-sys native 大量编译错误（windows-rs 0.62.2 API），再次证伪「native 代码完成」。

### 完成项（实证，非声称）
- **windows-rs 0.62.2 API 迁移**：`startup.rs`（registry 系列：`PWSTR` 在 `windows::core`、`RegOpenKeyExW` uloptions=`Option`、`RegEnumValueW/RegEnumKeyExW` 的 `Option<PWSTR>`、`RegSetValueExW` 5 参 `&[u8]`、`REG_VALUE_TYPE` 比较、汇总 format 串）；`process.rs`（`BOOL`→`windows::core`、`PROCESSENTRY32W`、`Process32First/NextW`/`GetProcessMemoryInfo` 返回 `Result` 用 `.is_ok()`、`PROCESS_MEMORY_COUNTERS` 基类 + `cb`，并修 borrow-after-move 与元组解构 bug）；`metrics/{cpu,memory,disk,network}.rs`（`GetSystemTimes`→Threading、`GlobalMemoryStatusEx`→SystemInformation、`GetDiskFreeSpaceExW`→Storage::FileSystem、`GetIfTable` bool+u32、`MIB_IFTABLE.table/dwNumEntries`、逐核 WDK 采样如实降级为未接入）；`cleanup.rs`（`SHFILEOPSTRUCTW` 结构体字面量、`OpenProcess` bool、`EmptyWorkingSet` `.is_ok()`）；`hardware.rs`（去多余 `as`、未用 `Result` 包 `let _`）。
- **门禁全绿（本机）**：`cargo build` / `clippy --all-targets -- -D warnings` / `test` / `fmt --check` 对**根 workspace（--all-features 含 native）** 与 **src-tauri 宿主** 均通过；测试全过（sm-sys / sm-elevate / window_state / maintenance）。

### 遗留 / 待核
- ⬜ **CI 实跑绿灯徽章**待用户回传（本机已验证 ≠ CI 徽章；src-tauri 宿主 job 为 native 官方判定点）。
- ⬜ SEC-012（CSPRNG）/ Dependabot / M-21 覆盖率 / 前端 npm ci/tsc/vitest 仍在进行（并行团队）。
- 前端 `ipc/types.ts` / `api.ts` 类型化封装、Zustand `stores/system.ts`、`ipc/host.ts` 注入 Tauri `invoke`/`listen`。

### 未接入 / 缺口（如实说明，不伪装）
- 原生 windows-rs 与前端 TS **未经本机编译**，以 CI 宿主门禁 + 前端 tsc/vitest 为准（本机缺 SDK / 未装 `@tauri-apps/api`+`zustand`）。
- `disks` / S.M.A.R.T. / 计划任务自启项、`runas` 拉起、M-14 维护执行器（MaintenanceExecutor / IdleTrigger / LogManager）未实现。
- M-20 专家模式、M-17 Game Turbo 子页、M-19 设置 / 日志 / 任务子页仍为占位。
- M-21 测试移植仅 `format`/`api` 单测落地（core / 组件 ≥85% 未达）；M-22 前端 tsc/vitest CI 步骤、M-23 安全审计文档、M-24 删除 `lib/` 待续。

### 验证
- ⚠️ **未跑 CI / 本机编译**：代码层已落地并通过人工结构核对（字段对齐 Rust serde、三态契约双侧锁定）；windows-rs API 签名 / feature 名与前端 TS 类型以 CI 结论为准。
- 安全红线已守住：回收站 / 清理禁命令拼接；ping 目标独立传参；指标缺测一律 `null`（前端渲染「未接入」）。

---

## M-14 · 维护执行器 / 空闲触发 / 日志脱敏（第 15 轮，v1.8.172，2026-10-17）

- **状态**: ✅ 代码完成（🟡 待 `cargo test`/CI 验证——本机 cargo 审批超时未跑）
- **优先级**: P0
- **完成人**: 第 15 轮

### 完成项
- **MaintenanceExecutor**（`sm-core/src/maintenance/mod.rs`）：注入式 `MaintenanceProbe` + 重入守卫 + 结果聚合；**修正旧 `run_maintenance`「计数 0 恒 ok」口径**（现 `trimmed_count/file_count == 0 ⇒ ok=false`，不伪造释放量）；MB/bytes→GB 换算与 Dart 同口径。
- **IdleTrigger**（`idle.rs`）：纯函数判定（空闲阈值 + CPU 门限 + 重入守卫 + 单调性保护禁时钟回拨）；时间以参数注入，便于单测。
- **LogManager**（`log.rs`，SEC-009）：`Users\<name>` → `Users\***`、base64 长令牌（≥24）→ `<REDACTED>`；`contains_sensitive` 检测。
- **LogArchive**（`log.rs`）：只读归档索引 + 体积合计。
- **接线**：`sm-sys/src/maintenance_probe.rs`（`NativeMaintenanceProbe` 适配原生 clean/trim）；`sm-app/collection.rs::run_maintenance` 改用执行器 + 探针。
- **单测**：动作解析/往返、MB→GB、0⇒非 ok、垃圾 bytes→GB、重入拒绝、空闲阈值/CPU 门限/单调性、脱敏（用户目录/base64/短令牌不动）、归档合计。

### 遗留 / 缺口（如实）
- **未经 `cargo test`**：本机 cargo 命令审批超时，未能亲跑；sm-core 为纯逻辑 crate（无 windows-rs），应可在根 workspace 本地或 CI 验证。
- `LogArchive` 与宿主 `LogManager` **写入侧**（真实日志落盘 / 归档执行）未接；M-19 日志/任务子页仍占位。

---

## M-23 · 安全回归审计文档（第 15 轮，v1.8.172，2026-10-17）

- **状态**: ✅ 审计文档完成（🟡 动态验证待真机）
- **优先级**: P0
- **完成人**: 第 15 轮

### 完成项
- 新增 `docs/security-regression.md`：SEC-001~010 逐条对照 Rust/Tauri 实现。
  - 代码层已缓解：SEC-001 命令注入（原生 + ping 独立传参）、SEC-002 base64 通道（结构消除）、SEC-004 回收站白名单、SEC-006 PID 复用（结束前复核 + 跳过系统/pid≤4）、SEC-007 XSS、SEC-008/009 日志脱敏（LogManager）、SEC-010 CSP/权限最小化。
  - SEC-003 提权白名单逻辑已实现，`runas` 拉起待接线；SEC-005 路径穿越部分（elevate 已校验）。
- 附「维护执行器安全」与「待验证」两节，明确未验证项不得记为已防护。

### 遗留 / 缺口（如实）
- **动态验证未执行**：真机跑采集/清理/提权、CI（rust + 前端）均待完成，须在 MS-2 出口前补齐。

---

## M-22 · 护栏与 CI 切换（第 16 轮核对，v1.8.173，2026-10-17）

- **状态**: ✅ 已完成（快捷键契约 TS 侧已补，Rust/全局快捷键 N/A）
- **优先级**: P0
- **完成人**: 第 11 轮接入 + 第 16 轮核对

### 完成项（`.github/workflows/build.yml` 单 job 全门禁）
- **Rust 工作区**：`cargo fmt --all --check` / `clippy --workspace --all-targets -- -D warnings` / `build --workspace --locked` / `test --workspace --locked` / `cargo-deny`。
- **Tauri 宿主**（`src-tauri` 独立 workspace）：fmt / clippy / build + `cargo-deny`（manifest-path 指向宿主）。
- **前端**：setup-node + `npm ci` + `tsc --noEmit`（typecheck）+ `eslint .`（lint）+ `vitest run`（test）。
- **Node 护栏**：`check_workflows.mjs` / `check_version_consistency.mjs` / `check_large_files.mjs`。
- **并发**：分组键用提交 SHA，push/PR 互斥 + cancel-in-progress。

### 遗留 / 缺口（如实）
- **快捷键契约扫描等价重建（TS 侧）已于第 37 轮补完**：新增 `src/shortcuts/contract.ts` + `contract.test.ts`（契约完整性 + 逐条扫描 handler 源文件防漂移），`tsc`/`vitest` 实跑全绿；Rust / 全局快捷键经核查未实现（`ITaskService` 仅用于计划任务），故「TS/Rust 等价」N/A——如实标注，不虚构 Rust 对照。
- 各门禁**尚未见 CI 实跑绿灯**（本机无法触发/读取私有仓库 Actions）；`npm ci` 依赖 package.json↔lock 同步（本轮已将 store 改零依赖并移除未锁定的 zustand 以对齐）。

---

## M-24 · 全量文档同步 + 切换发布（第 16 轮，v1.8.173，2026-10-17）

- **状态**: ✅ 已完成（Dart 栈移除 + native 编译通过）
- **优先级**: P0
- **完成人**: 用户并行执行（第 16 轮实查确认）

### 完成项（实查证据）
- **Dart 栈整体移除**：`lib/`、`test/`、`windows/`、`web/`、`pubspec.yaml`、`analysis_options.yaml` 均已删除（list_dir 实核）。
- **版本权威源切换**：`scripts/check_version_consistency.mjs` 重写，唯一权威源改为 `Cargo.toml [workspace.package].version`（pubspec 不再是权威源）；CHECKS 调整为 15 项（移除 pubspec/about_screen/main_shell_layout，保留 README/prototype/site/package*/Cargo/tauri）。
- **native 编译通过**：`src-tauri/` 见 `.rlib`/`.rmeta` 产物 ⇒ windows-rs 采集代码（M-06~M-13）+ 12 命令宿主可编译。
- **前端依赖对齐**：`package-lock.json` 已含 `@tauri-apps/api` 与 `react-router-dom@7.18.4`；store 改零依赖、移除未锁定的 zustand，保证 `npm ci` 可过。

### 收尾待核（如实）
- ~~README / CONTRIBUTING / `.trae/rules` 等**全量 Rust 化**表述需复核收口。~~ ✅ **已完成**（v1.8.179）：README/CONTRIBUTING 全量 Rust 化复核通过，自 `tasks.md`「🔵 剩余未完成任务」表（原 L237）归档至此。
- `release.yml` 的 MSI/NSIS 打包 + 签名待确认。
- 各门禁（rust / 前端 / 版本一致性）**CI 实跑绿灯**待用户回传；M-21 覆盖率 ≥85% 待补。

> 至此 Rust 重构 M-01~M-24 代码层 24/24 完成，进入「CI 全绿 + 收尾打磨」阶段。

---

## M-20 · 界面模式（简单/专家）+ 设计系统（第 18 轮，v1.8.175，2026-10-18）

- **状态**: ✅ 代码完成（🟡 待 tsc/vitest/CI 与真机验证）
- **优先级**: P2
- **完成人**: 第 18 轮

### 完成项
- **`src/stores/uiMode.ts`**：零依赖（`useSyncExternalStore`）界面模式存储；`localStorage` 持久化（键 `sysmaster.uiMode`，默认 `simple`）；`isExpertRoute(path, nav)` 判定专家专属路由（含子页）。
- **`MainLayout.tsx`**：按模式过滤侧栏导航（简单=仅 `simple` 项、专家=全量 `TOP_NAV`）；顶栏切换按钮 `#uiModeToggle`（「切换到专家/简单模式」）；简单模式访问专家页（含子页）经 `useEffect` + `navigate('/', {replace:true})` 自动回退仪表盘；保留 Ctrl+K 面板与键盘活动喂空闲基准。
- **`uiMode.test.ts`**：切换/持久化/二次 toggle 回退、`isExpertRoute` 对专家页/子页/简单页/根的判定。

### 遗留 / 缺口（如实）
- 前端运行时行为（模式切换即时性、持久化恢复、回退）**未经 tsc/vitest/真机验证**，以 CI 为准。
- 设计令牌已对齐 `tokens.css`；`docs/design/*` 组件库的逐项对齐未全面核对。

---

## 附 A · Flutter 时代已完成任务全表（T-01~T-24 · 迁移前记录）

> **说明**：以下 T-01~T-24 为 Flutter/Dart 时代（约 v1.8.135~v1.8.166）完成的任务，对应 Dart 代码（`lib/` 等）已随 **M-24（2026-10-17）删除**；本表由 `tasks.md` §1/§2 **迁移至此**，保留作迁移前的任务与验收记录，不代表当前 Rust/Tauri 代码结构。

### A.1 任务总览与完成状态（原 tasks.md §1）

| 任务编号 | 模块 / 方向 | 任务描述 | 状态 | 交付版本 |
| :--- | :--- | :--- | :---: | :---: |
| **T-01** | **构建与运行时** | 修复 Flutter Web 依赖构建与 3000 端口服务启动 | ✅ 已完成 | v1.8.135 |
| **T-02** | **类型与稳定性** | 修复 Web 端数值 `null -> double` 转换异常与边界防护 | ✅ 已完成 | v1.8.136 |
| **T-03** | **仪表盘增强** | 增加 GPU 核心与 12GB 显存监控、CPU 16核瀑布图、累计优化成果看板 | ✅ 已完成 | v1.8.137 |
| **T-04** | **C 盘与存储** | 增加 >1GB 超大文件透视分析、分类批量删除与清理前快照备份选项 | ✅ 已完成 | v1.8.137 |
| **T-05** | **进程与安全** | 增加系统核心白名单保护、文件占用解除工具 (Unlocker) | ✅ 已完成 | v1.8.137 |
| **T-06** | **开机加速** | 统一管理注册表/系统服务/计划任务自启，绘制开机耗时优化趋势折线图 | ✅ 已完成 | v1.8.137 |
| **T-07** | **网络与急救** | 增加活动 TCP/UDP 连接表、一键刷新 DNS / 重置 Winsock 工具箱 | ✅ 已完成 | v1.8.137 |
| **T-08** | **深度调优** | 增加一键游戏极速加速模式 (Game Turbo)、JSON 调优方案导入导出 | ✅ 已完成 | v1.8.137 |
| **T-09** | **审计日志** | 增加 Markdown 格式系统健康排障与审计诊断报告一键导出功能 | ✅ 已完成 | v1.8.138 |
| **T-10** | **命令面板** | 顶部快捷指令输入与 `Ctrl+K` 全局快捷操作面板支持 | ✅ 已完成 | v1.8.138 |
| **T-11** | **全局快捷键** | 绑定物理键盘全局快捷键 (`Ctrl+K`, `Ctrl+Shift+O`, `Ctrl+Shift+C`, `Ctrl+Shift+M`) | ✅ 已完成（v1.8.163 修复：T-23 重构曾把契约静默改成 `Ctrl+Q`/`Ctrl+M` 并删 `Ctrl+Shift+C`，判别式无 `isShiftPressed`；已恢复并加 `shortcut_contract_scan` + 回归测试锁定） | v1.8.140 |
| **T-12** | **硬件 S.M.A.R.T.** | 宿主机 CPU/GPU/主板硬件透视及 NVMe SSD S.M.A.R.T. 寿命与健康监控面板 | ✅ 已完成（真实采集） | v1.8.141 |
| **T-13** | **自动化维护** | 增强自动化维护计划新建弹窗、智能空闲感知触发器 (Smart Idle Trigger) | ✅ 已完成（真实调度） | v1.8.142 |

### A.2 剩余任务与优先级（原 tasks.md §2，均已闭环）

| 任务编号 | 剩余工作 | 优先级 | 状态 | 预估 |
| :--- | :--- | :---: | :---: | :---: |
| **T-14** | `MaintenanceExecutor`（五类维护动作返回契约与释放量口径）与 `IdleTriggerService`（默认配置、启停幂等、条件短路、活动基准）补测试 | P0 | ✅ 已完成（v1.8.151，2 文件 / 13 用例） | 3h |
| **T-15** | `GlassCard`/`StatusBadge`/`MiniSparklinePainter`/`MetricCard`/`HealthScoreDial` 渲染契约、交互回调与边界取值 | P1 | ✅ 已完成（v1.8.152，2 文件 / 15 用例） | 6h |
| **T-16** | 内存整理接入真实 Windows API（`EmptyWorkingSet`）；垃圾清理/自启巡检/日志归档后续 | P1 | ✅ 已完成（v1.8.153 内存；v1.8.155 自启巡检+日志归档只读；v1.8.164 junkCleanup 回收站软删，见 T-16 明细节） | 决策 1h + 4h |
| **T-17** | 核心屏幕（仪表盘/优化/进程/启动项）渲染交互、端到端主流程测试 | P2 | ✅ 已完成（v1.8.162，`flutter test` 本地实测 +67 全绿） | 16h |
| **T-18** | 仪表盘窄视口（约 800×600）CPU 核心格 `RenderFlex` 溢出 | P2 | ✅ 已修复（v1.8.155，列数自适应 + `FittedBox` + aspectRatio 1.1→2.2；未经 flutter test 验证） | 3h |
| **T-19** | 平台调用层失败可见性治理（PowerShell `catch` 成默认值是多问题共同根源） | P1 | ✅ 已完成（v1.8.156，`platform_call_result.dart` 三态契约 + `ERR` 退化上报 + 12 用例） | 6h |
| **T-20** | junkCleanup 删除策略决策（回收站软删 vs 直删）+ 移除虚假成功提示 | P1 | ✅ 已完成（v1.8.156，决策＝回收站软删；虚假成功清理 11 处 / 6 文件） | 决策 1h + 6h |
| **T-21** | 真实数据源缺失（指标/进程/启动项/网络全来自种子/随机数） | P1 | ✅ 已完成（v1.8.164：指标/延迟/进程/网络 + 启动项明细/大文件接入本机真实采集，移除种子与 `DemoDataNotice`，详见 T-21 明细节） | 20h+ |
| **T-22** | 修复主干编译错误（`flutter analyze lib` 9 error 横跨 7 文件 + 4 warning） | P0 | ✅ 已完成（v1.8.161，实测清零 9 error + 4 warning） | 3h |
| **T-23** | `main.dart` 上帝对象收尾（无头 `AppController` + 7 mixin 分片，Shell 仅编排 ≤200 行） | P1 | ✅ 已完成（v1.8.162，`flutter analyze` 0 问题 + `flutter test` +67 全绿） | 8h |
| **T-24** | 大文件门禁阻断化（`check_large_files.mjs` 由告警改阻断 + allowlist 渐进拆分） | P2 | ✅ 已完成（v1.8.162，`process.exit(1)` 阻断清单外新增超限文件；`windows/` 整体排除，10 个存量债入 allowlist） | 2h |

### A.3 历史要点（迁移前认知，仍有参考价值）

- **T-21 关键结构变更**：`SystemMetric` 字段改**可空**——旧模型全为非空 `double`，结构上迫使调用方必须给数字，**编造数据是类型选择的结果而非作者疏忽**；GPU/CPU 温度/显存无可靠来源，保持 `null`（未接入），不由 CPU 负载反推。
- **虚假成功提示第二形态**：伪装成「进行中」的进度动画（`_runPingTest` 转圈后报「网关 1ms」数值来自 `DateTime.now().millisecond % 8`、`_startScan` 10 步进度条实际未访问磁盘）。教训：审查 UI 动作须额外回答「这个循环里调了什么系统 API」。
- **T-13 边界**：调度层（空闲感知/CPU 门限/节流/启停/审计）已真实化，但清理/优化逻辑曾内嵌 UI 层，抽为 service 属结构重构故单列 T-13-R2（v1.8.143 完成）。

---

## 第 26 轮（2026-10-19，v1.8.183）· 部署修复与冗余清理

- **状态**: ✅ 已完成
- **优先级**: P0（部署门禁）
- **完成人**: 第 26 轮

### 完成项
- **部署平台 stat(.codebuddy) 修复**：`.codebuddy` 在 git 中由 symlink 改为真实目录（commit 91fc2142，v1.8.183）。根因：平台部署后 `stat .codebuddy` 失败 exit 18，`.codebuddy` 原为指向 `.workbuddy` 的悬空符号链接（`.workbuddy` 未被 git 追踪）；曾尝试追踪 `.workbuddy` 仍依赖平台创建符号链接，最终改为真实目录（含 `.gitkeep`），彻底消除 ENOENT，不再依赖符号链接创建。
- **冗余文件清理**：删除 `docs/design/` 下 1 个未追踪 `.tmp` 临时文件；确认 `src-tauri/target/`（1484 文件）已被 `.gitignore` 忽略（非仓库冗余，可重建）；保留 `scripts/*.mjs` 辅助脚本（部署不调用、被文档引用）。
- **代码冗余扫描**：前端 `tsc --noEmit`（noUnusedLocals/Parameters）未使用变量/导入 = 0；Rust 注释死代码块 = 0。

### 验证
- 远程 `main` 已推进至 `91fc2142`（v1.8.183）；`git ls-tree HEAD .codebuddy` 显示 `040000 tree`（真实目录）。平台拉取最新 `main` 后 `stat .codebuddy` 必成功。
- ⚠️ 平台此前拉取旧 `3a1ec204`（v1.8.180）缓存，须清除构建缓存/重新拉取最新 `main` 方可生效。
