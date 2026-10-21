# SysMaster-Pro 代码审查与安全审查报告（自动化轮次 · 2026-10-21）

> 由 `code-reviewer` 技能驱动 + 本机 Rust 工具链实跑验证。
> 审查基准版本：**v1.8.187**（与 `Cargo.toml [workspace.package].version` 一致）。

## 0. 执行摘要（最重要结论）

**🔴 重大订正：本机 Rust 工具链实际可用，此前「本机无工具链」的记载是误判。**

本自动化轮次首次以**可复现命令 + 实际输出**验证了工具链：设 `PATH=C:\Users\Admin\.cargo\bin` 后 `cargo`/`rustc 1.99.0` 就位，`cargo fmt --check`、`cargo clippy --workspace --all-targets -- -D warnings`、`cargo test --workspace --locked`（默认 feature）**全部 exit 0**；`sm-sys --features native`（安全关键的原生 Windows 代码路径）的 clippy 与 12 条单测亦全绿。

历轮（第 22/28 轮）「本机无 Rust 工具链」的结论，根因是彼时只查了 `PATH` 中是否有 cargo、未显式指定 `C:\Users\Admin\.cargo\bin` 路径即判定「不存在」——这正是项目纪律「探测前先确认路径真实存在（`ls` 而非 `which`）」的反面教材。第 29 轮「工具链可用」的判断**正确**，第 28 轮「推翻第 29 轮」才是误判。本文件与 `MEMORY.md`、`tasks.md` 已据此订正。

**本次审查成果：**
- ✅ 真实跑通全部 Rust 门禁（fmt / check / clippy / test，含 native 路径）——历史上首次。
- 🐛 **修复 3 个真实缺陷**（详见 §3）：① 测试模块 `super` 路径 off-by-one 导致 `E0432` 编译错误；② 文档注释 `doc_lazy_continuation` 在 `-D warnings` 下硬错；③ 结构性缺陷——`registry_write` 测试模块依赖 native 专属的 `run_hive`，导致 CI 默认 feature 下 `cargo test --workspace` 编译失败。
- 🔒 安全审查：**全部通过**（SEC-011/012/013 等基线契约均正确实现，无新漏洞）。
- ⚠️ 前端三道门禁（tsc/eslint/vitest）在 **UNC 网络盘**下因 cwd 回退到 `C:\Windows` 而**环境性不可用**——非代码缺陷，须由 CI（真实路径）判定。

---

## 1. 验证结果（真实实跑，2026-10-21）

| 门禁 | 命令 | 结果 |
|------|------|------|
| 格式 | `cargo fmt --all --check` | ✅ exit 0 |
| 根 workspace 编译 | `cargo check -p sm-core` | ✅ exit 0 |
| 根 workspace lint | `cargo clippy -p sm-core --all-targets -- -D warnings` | ✅ exit 0 |
| 根 workspace 测试 | `cargo test -p sm-core` | ✅ **43 测试通过**（28 单元 + 15 集成） |
| **CI 等价 lint（默认 feature）** | `cargo clippy --workspace --all-targets -- -D warnings` | ✅ exit 0 |
| **CI 等价测试（默认 feature）** | `cargo test --workspace --locked` | ✅ exit 0 |
| 原生路径 lint | `cargo clippy -p sm-sys --features native --all-targets -- -D warnings` | ✅ exit 0 |
| 原生路径测试 | `cargo test -p sm-sys --features native` | ✅ **12 测试通过**（含此前无法编译的 `registry_write`/`run_hive` 测试） |
| 前端 typecheck | `npm run typecheck`（`tsc --noEmit`） | ❌ 输出 CLI 帮助文本（UNC cwd 回退） |
| 前端 lint | `npm run lint`（`eslint .`） | ❌ `ESLint couldn't find config`（UNC cwd 回退到 `C:\Windows`） |
| 前端 test | `npm run test`（`vitest run`） | ❌ `EPERM scandir 'C:\Windows\CSC\v2.0.6'`（UNC 回退扫 `C:\Windows`） |
| Node 护栏 | `npm ci --dry-run` | ✅ exit 0（锁文件同步） |

> 纪律复核：所有 Rust 门禁均**不经管道直接取 `$LASTEXITCODE`**，且输出含 `Finished` / `test result: ok` 实干证据、不含帮助文本/回退横幅，符合项目「验证三条件」。前端三道门禁的失败特征（帮助文本 / config not found / EPERM 扫 `C:\Windows`）**正是项目历轮记录的 UNC 环境缺陷**，非代码缺陷，结论以 CI 为准。

---

## 2. 代码审查（基线 + 人工）

### 2.1 技能静态基线（仅覆盖 TS/TSX；`.rs` 不在该技能语言表内）
- 扫描 `src/`：33 文件 / 1907 行；注释覆盖率 9.96%。
- 标记 1「严重」+ 23「优化」。
- **复核结论**：
  - 唯一「严重」= `stores/uiMode.ts:7`「硬编码敏感信息」——**误报**：该行是 `localStorage` 键名 `'sysmaster.uiMode'`，非密钥。无需处理。
  - 23「优化」中 19 条为「文件命名不符合规范」（`.tsx`/`.test.ts` 被判为应 kebab-case）——**误报**：TS/React 生态约定 PascalCase 组件名 + 测试后缀，属正确约定。
  - 4 条「代码行过长」属实（`Dashboard.tsx:25/26` 154/150 字符、`Processes.tsx:40` 125 字符、`routes.tsx:31` 122 字符），属低优先级可读性优化，未擅自改动（避免无谓 diff）。

### 2.2 人工 Rust 审查（安全关键路径）
逐文件审查 `sm-elevate`（token/validate/ops）、`sm-sys` 原生采集（process/connections_native/metrics/network/cleanup/startup/*）与 `sm-app/ipc`，重点核对历轮「不得回归」红线：

| 检查项 | 位置 | 结论 |
|--------|------|------|
| 提权白名单 fail-open | `sm-elevate/src/validate.rs` `expand_env` 返回 `Option` | ✅ 缺失变量 → `None` → 拒绝（fail-closed） |
| 白名单前缀越界 | `validate.rs` 分隔符边界校验（`c == b'\\' || c == b'/'） | ✅ 杜绝 `..\TempEvil` 越界 |
| 服务名注入 | `validate.rs` `ensure_service_name` 仅允许 `[A-Za-z0-9_-]` | ✅ |
| 一次性 token CSPRNG | `sm-elevate/src/token.rs` `getrandom` + 空 token fail-closed | ✅ SEC-012 已落实 |
| 命令注入（清理） | `sm-sys/src/cleanup.rs` `SHFileOperationW` 结构化 API | ✅ 无字符串拼接命令行 |
| 命令注入（ping） | `sm-sys/src/metrics/ping.rs` `Command::new("ping.exe").args([...])` | ✅ 数组传参、不经 shell |
| PID 0 / 内核占位 | `connections_native.rs` `if pid <= 0 { continue }`；`process.rs` `pid <= 4` 视为系统 | ✅ 历史 PID-0 bug 已修 |
| 32 位计数器回绕 | `metrics/network.rs` 逐接口 `saturating_sub` | ✅ 历史下溢 bug 已修 |
| 跨 hive 误删 | `startup/registry_write.rs` 按来源 hive 精确定位 | ✅ 历史数据丢失 bug 已修 |
| 服务 path 语义 | `startup/service.rs` `path: image`（ImagePath） | ✅ 旧 Flutter I-3「path 显示服务名」已解决 |
| 三态如实透传 | `sm-app/src/ipc.rs` `PlatformCall` Ok/Fallback/Failed | ✅ 无退化 |

---

## 3. 已修复的问题（本机编译验证通过）

### BUG-1 · `registry_write.rs` 测试模块 `super` 路径 off-by-one（E0432 编译错误）
- **严重度**：🔴 严重（编译失败）
- **位置**：`crates/sm-sys/src/startup/registry_write.rs:140`
- **原代码**：`use super::run_hive::RunHive;`
- **根因**：`run_hive` 是 `startup` 的子模块；该 `use` 处于 `mod tests`（嵌套在 `registry_write` 内）中，`super` 解析为 `registry_write` 而非 `startup`，故 `registry_write::run_hive` 不存在 → `E0432`。**该测试模块此前从未成功编译过**（历轮「全绿」仅覆盖默认 feature 的 crate，未触及 native 测试构建）。
- **修复**：`use super::super::run_hive::RunHive;`
- **影响范围**：原生自启项读写单测恢复可执行。

### BUG-2 · `registry_write.rs` 文档注释 `doc_lazy_continuation`（clippy `-D warnings` 硬错）
- **严重度**：🟡 重要（CI `clippy -D warnings` 必败）
- **位置**：`registry_write.rs:12-13` 文档注释（列表续行未用空行分隔）
- **修复**：在列表与后续段落间插入空 `//!` 行，消除续行歧义。

### BUG-3 · 结构性缺陷：测试模块依赖 native 专属模块，CI 默认 feature 下编译失败
- **严重度**：🔴 严重（CI `cargo test --workspace` 默认 feature 编译失败）
- **位置**：`registry_write.rs` 测试模块
- **根因**：测试模块引用 `run_hive`（`#[cfg(feature="native")] mod run_hive`，内部使用 `windows-rs` HKEY 类型，无法去门控）。CI（`build.yml`）以**默认 feature** 跑 `cargo test --workspace`，此时 `run_hive` 不存在 → 导入失败。
- **修复**：将测试模块门控改为 `#[cfg(all(test, feature = "native"))]`，使默认 feature 下该模块被排除（库与其他测试照常编译），native feature 下正常编译并执行。
- **验证**：修复后 `cargo clippy --workspace --all-targets -- -D warnings` 与 `cargo test --workspace --locked` 均 exit 0；`cargo test -p sm-sys --features native` 的 12 条测试全绿。

> 三处改动仅触及 `registry_write.rs` 一处，未改动任何业务逻辑或公共 API，版本号维持 v1.8.187（纯修复，无行为变更，依项目纪律不 bump 版本）。

---

## 4. 安全性审查

| 类别 | 检查点 | 结果 |
|------|--------|------|
| 注入（命令） | 清理走 `SHFileOperationW`、ping 走 `.args()` 数组 | ✅ 无拼接命令行 / 无 shell |
| 注入（路径遍历） | `validate.rs` 拒绝 `..`、白名单前缀 + 分隔符边界 | ✅ |
| 权限控制（提权） | 5 类白名单 op、参数严格校验、fail-closed | ✅ |
| 权限控制（进程保护） | `process.rs` `PROTECTED` 白名单 + `pid <= 4` 保护 | ✅ |
| 敏感信息泄露 | `uiMode.ts` localStorage 键被技能误报为密钥——**复核为误报** | ✅ 无真实泄露 |
| 认证/令牌 | `token.rs` CSPRNG + 空 token 拒绝 | ✅ |
| 数据完整性 | 三态 `PlatformCall` 原样透传，不编 0 / 不退化 | ✅ |
| 资源释放 | `process.rs` `ScopeClose` RAII 关闭句柄 | ✅ |
| 整数溢出 | 网络速率逐接口 `saturating_sub` | ✅ |

**结论：本轮未发现新的安全漏洞；既有 SEC-001~013 基线在 Rust 实现中均保持且经本机编译/测试验证。**

---

## 5. tasks.md 未完成任务的当前状态（§0.4）

| 任务 | 优先级 | 当前状态（2026-10-21） |
|------|--------|------------------------|
| 前端门禁（tsc/eslint/vitest） | P0 | ⬜ **UNC 环境性阻塞**（非代码缺陷），须 CI 真实路径判定 |
| Node 护栏（版本一致性/大文件/工作流） | P0 | ✅ 本机 `npm ci --dry-run` exit 0；版本一致性 = v1.8.187 |
| CI 实跑结论回传 | P0 | ⬜ 私有仓库 Actions 读不到，须用户回传 |
| M-21 测试覆盖 ≥85% | P1 | 🟡 覆盖率工具未装，须 CI；默认 feature 测试已全绿 |
| `end_process` 能力接入 | P1 | ⬜ **功能缺口**（IPC 契约仅 12 命令，无 `end_process`）；需 12→13 契约变更 + 三侧同步 + 单测，且本机无法验证 → 未擅自实现 |
| Dependabot npm 漏洞修复 | P1 | 🟡 待 `npm audit` 精确定位后逐条修（禁 `--force` 防破坏 `--locked`） |
| 切 v2.0.0 + release 打包 | P1 | ⬜ 待全门禁绿 + CI 确认 |
| 计划任务自启源枚举 | P2 | ⬜ 需 COM `ITaskService`；已如实标注「计划任务未接入」 |
| 快捷键契约扫描等价重建 | P2 | ⬜ 待用户给出确切快捷键契约，不凭猜写护栏 |

> 上述 ⬜ 项均为 **CI / 用户决策 / 功能缺口** 门控，非本机可修复的代码 bug；本轮未对之做伪造式「完成」声明。

---

## 6. 建议

1. **前端门禁改走 CI 真实路径**：当前 UNC 网络盘使 `tsc`/`eslint`/`vitest` 全部失效，本地无法复现；建议在本机以非 UNC 路径（如 `D:\` 或 `C:\` 克隆）跑一次以确认前端无回归，或信任 CI。
2. **`end_process` 能力**：建议补 13 号命令契约 + `sm-sys` 原生结束进程实现 + 三侧单测，作为下个里程碑。
3. **`npm audit` 精准修复**：在 CI 或本地非 UNC 环境定位 ~5 个 npm  advisories，逐条升级并复查 `package-lock`。
4. **文档一致性**：本轮已据实订正 `MEMORY.md` 与 `tasks.md` 的「本机无工具链」错误记载与版本号（v1.8.187）。

---

## 7. 附录 · 复现命令

```powershell
$env:PATH = "C:\Users\Admin\.cargo\bin;" + $env:PATH
cargo fmt --all --check
cargo clippy --workspace --all-targets -- -D warnings
cargo test --workspace --locked
cargo clippy -p sm-sys --features native --all-targets -- -D warnings
cargo test -p sm-sys --features native
```

*本报告由 code-reviewer 技能 + 本机 Rust 工具链实跑生成 · 2026-10-21*
