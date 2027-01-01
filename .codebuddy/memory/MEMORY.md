# SysMaster-Pro 长期记忆（MEMORY.md）

> **定位**：跨会话稳定事实、用户偏好与核心决策；短期过程见 `YYYY-MM-DD.md` 历史档案（§6 索引）。
> **更新**：2026-12-21 ｜ **权威版本**：v1.8.225（以根 `VERSION` 为准，实查；由脚本自动同步全部槽位）
>
> **标记图例**（每条结论均标注，便于判断可否直接采用）：
> - 时效：`[现行]` 当前有效 ｜ `[规划]` 已决策未执行 ｜ `[历史]` 仅回溯 ｜ `[失效]` 已被推翻，勿引用
> - 可信：`[实测]` 本会话工具输出证实 ｜ `[代码核实]` 读取源码确认 ｜ `[用户决策]` 用户明确指示 ｜ `[推断]` 需复核
>
> 与规范文档保持引用一致：[`.codebuddy/rules/project_rules.md`](../rules/project_rules.md) · [`docs/standards/README.md`](../../docs/standards/README.md)。

---

## 0. 快速入口

| 要查什么 | 去哪里 |
| -------- | ------ |
| 项目现状 / 架构 / 版本 | §1 |
| 协作纪律 / 用户偏好 | §2 |
| 安全红线 / 不可违背约束 | §3 |
| 门禁命令 / CI / 工具链 | §4 |
| 关键决策来龙去脉 | §5 |
| 某天发生了什么 | §6 历史档案索引 |
| 某条旧结论是否还能用 | §7 已失效信息清单 |
| 已知限制 / 后续待办 / 现行文档入口 | §8、[`docs/current/README.md`](../../docs/current/README.md) |

## 1. 项目现状 `[现行]`

- **定位**：Windows 10/11 64 位专属系统性能优化工具。
- **实现**：纯 Rust 工作区——Iced 0.14 UI（`crates/sm-ui`，10 屏：6 基础 + 4 专家）+ `crates/{sm-core,sm-sys,sm-app,sm-elevate}` + `windows-rs` 原生 API。`[代码核实]`
- **宿主 / 发布**：第 97 轮起 CI / Release 已切至构建、冒烟、打包 `sm-ui.exe`；`src-tauri/`（Tauri 2，独立 workspace）降为待清理过渡宿主，不再进入发布产物；`site/` 纯 HTML 介绍页（非应用前端）。切换代码已落盘，待 CI 验证。`[代码核实]`
- **已移除**：React/TS/Node/Vite/Zustand 前端、`src/`、根 `package.json`、Flutter/Dart/`lib/`/`pubspec.yaml`、`windows/`、`web/`——根 `package.json`/`src`/`lib`/`pubspec.yaml` 实测均不存在；`no_frontend_drift.rs` 守卫防回流。`[实测]`
- **版本**：权威源 = 仓库根 `VERSION`（当前 **1.8.225**）；`Cargo.toml` / 双锁文件 / 站点 / 原型 / 现行文档头由 `scripts/version_sync.mjs` 自动同步，`scripts/check_version_consistency.mjs` 校验全部槽位；MSRV 1.99。`[实测]`
- **现行文档**：`docs/current/`（L2，7 份 + 索引 + `openapi.yaml`）是用户与接口文档入口，覆盖安装配置、10 屏操作、FAQ、API 契约与优化建议；权威链 `CONTRIBUTING.md` → `docs/ARCHIVE.md` → `docs/INDEX.md`，历史 Flutter / React 文档为 L3 冻结档案。`[实测]`
- **许可证**：**GPL-2.0-only**（旧记载 MIT 已作废）。`[代码核实]`
- **仓库**：`https://github.com/sutchan/SysMaster-Pro.git`，`main` 为唯一活跃主干。`[实测]`
- **CI**：`build.yml` 五 job（`rust` / `sm-ui` / `coverage` / `windows-app` / `auto-release`）+ `release.yml`；覆盖率 job 已配置但真实覆盖率未知，全部编译结论以 CI 为准。`[代码核实]`
- **跨轮状态**：[`docs/STATE.md`](../../docs/STATE.md) 为跨轮状态与已知坑唯一入口（当前第 97 轮，多项代码已落盘待 CI）；任务仍以 `docs/tasks.md` 为准，不建第二份状态文件。`[实测]`

## 2. 用户偏好与协作纪律（长期有效）

- **语言与风格**：始终中文、精简直奔要点，避免冗余铺垫。`[用户决策]`
- **文档**：`.md` 不拆分（即使 >200 行）；仅代码文件 >200 行按职责拆分。`[用户决策]`
- **版本**：每次改动 bump 最小版本；**仅被改动文件**更新头注释，禁止全仓批量刷写。`[用户决策]`
- **提交**：UTF-8 中文提交用 `write_to_file` 写消息文件 + `git commit -F`，禁 `node -e`/`echo` 传中文；格式 `<type>: <description>`。`[用户决策]`
- **语义化 id**：前端/HTML 元素加 kebab-case 语义化 id（本项目前端已删，规则保留给 `site/` 与原型）。`[用户决策]`
- **如实红线**：禁止「未经工具链验证 / 虚假成功」的完成声明；「退出码 0」≠「验证通过」，须见实干证据；本机无法验证时明确标「待 CI 验证」。源于第 7/10 轮审查教训。`[用户决策]`
- **会话纪律**：会话间隙项目常被并行流程改动——每轮开始先 `git log` + `list_dir` + 实查版本，旧快照不可信。`[用户决策]`
- **编辑纪律**：同文件多处 `replace_in_file` 必须串行；批量编辑后重读或脚本核对真实落盘。`[用户决策]`
- **临时文件**：一律写 `.tmp/`（gitignore），会话结束清理本轮产物；正式脚本放 `scripts/`，产物放 `reports/` 等约定目录。`[用户决策]`

## 3. 架构硬约束与安全红线（长期有效）

> 权威定义见 [`AGENTS.md §0`](../../docs/openspec/AGENTS.md) 与 [`project_rules.md §4`](../rules/project_rules.md)；以下为跨会话高频使用的浓缩版。

- **依赖方向**：`sm-ui → sm-app → sm-sys → sm-core` 单向向下；`sm-elevate` 独立叶子；禁止反向依赖。`[代码核实]`
- **不漂移**：UI 仅 Rust/Iced；`crates/sm-core/tests/no_frontend_drift.rs` 由 CI 自动拦截前端回流。`[代码核实]`
- **i18n**：简中（默认）→ 繁中 → 英文三语齐全，文案集中 `sm-ui/src/i18n/table.rs`，占位符用 `tf()` 单趟插值。`[代码核实]`
- **三态如实**：`PlatformCall<T>`（`Ok`/`Fallback`/`Failed`）如实透传；指标缺测返回 `None`、UI 标「无数据」，禁止编 0。`[用户决策]`
- **执行安全**：结束进程须 `expected_name` 身份复核 + 失败 fail-closed；PID 越界（≤0 或 >u32::MAX）拒绝；核心进程白名单按**完整进程名常量判定，禁前缀/子串匹配**（防 `lsass2.exe` 伪装）；回收站软删/清理禁 shell 拼接；`ping` 目标独立传参。`[用户决策 + 代码核实]`
- **提权**：白名单 op + CSPRNG 一次性 token + 参数空串/超长/控制字符校验 + 路径前缀**边界校验**（禁删整个 Temp）。第 97 轮已接线文件握手、`--elevated` 分发与 `ShellExecuteExW(runas)`；token 禁克隆且 Debug 脱敏。代码已落盘，编译 / UAC / ACL 仍待 CI 与实机验证，不得提前宣称可用。`[代码核实]`
- **验证纪律**：未评估 ≠ 未测得；枚举/状态判断须有 else 兜底；验证护栏有级别缺口（语法级抓不住语义级缺陷）。源于第 5/9 轮审查。`[用户决策]`

## 4. 工程事实与门禁 `[现行]`

- **门禁命令**：`cargo fmt --all --check` → `cargo clippy --workspace --all-targets --locked -- -D warnings` → `cargo test --workspace --locked --exclude sm-ui`（UI 另测 `-p sm-ui`）→ `cargo deny check` → `node scripts/check_version_consistency.mjs` → `node scripts/check_large_files.mjs`（≤200 行）。`[实测]`
- **本机环境（2026-11-22 实测）**：`cargo`/`rustc`/`git`/`node` 可执行，`cargo fmt --all --check` 实跑通过；**缺 Windows SDK（`kernel32.lib`）**，链接类编译/单测结论须以 CI 为准。历史日志中「有/无工具链」反复翻转的结论**一律以此条为准**。`[实测]`
- **工具链补充（2026-12-21 实测）**：固定 `cargo +1.99.0-x86_64-pc-windows-msvc fmt` 可用；MSVC 无 `link.exe`，GNU 无 `dlltool.exe`，SDK 仅 arm64 导入库、缺 x64 `kernel32.lib`。clippy / build / test / 覆盖率均不可在本机执行；`cargo metadata --offline` 可解析锁文件。`[实测]`
- **`.codebuddy` 与 `.workbuddy`**：`.codebuddy` 为真实目录，`.workbuddy` 是指向它的符号链接；只写 `.codebuddy/`，勿双写。`[实测]`
- **大文件门禁**：`scripts/check_large_files.mjs` 扫描 `crates/` + `src-tauri/src/` + `src/`，阈值 200 行；`site/app.js` 等零依赖静态页豁免。`[代码核实]`
- **临时文件约定**：`.tmp/` 常驻（已固化于 HEAD `e0aae15a`）；一次性脚本用完即删或移入 `scripts/` 规范化。`[代码核实]`

## 5. 核心决策时间线（精简）

| 时间 | 决策 | 时效 / 可信 |
| ---- | ---- | ----------- |
| 2026-09-14 | 首次引入版本一致性与大文件门禁脚本（当时权威源 = pubspec） | `[历史]` 思想延续，权威源已改 Cargo.toml |
| 2026-10-13 | `release.yml` 分组键 `inputs.tag || github.ref_name`（防重复发布） | `[现行]` `[代码核实]` |
| 2026-10-15 | Rust 立项，egui→Tauri 2 定案；`tasks.md §0` 为唯一任务源 | `[现行]` `[用户决策]`（其中「React/TS 前端」部分已失效） |
| 2026-10-17 | M-24 删除 Flutter/Dart 全栈（139 文件）；版本权威源 pubspec→Cargo.toml | `[现行]` `[用户决策]` |
| 2026-10-18 | 发布策略：维持 1.8.x 至 CI 全绿，发布日切 v2.0.0；无证书先出未签名包 | `[规划]` **未执行**，当前 1.8.225 |
| 2026-10-23/24 | 实证 `src/` 为空（0 文件）→ 前端从未落地，改为纯 Rust Iced；code-reviewer 技能对 Rust 假阴性 | `[现行]` `[实测]` |
| 2026-10-28 | 大文件门禁等价重建并接入 `build.yml`；Dependabot 最新 2 漏洞（1 moderate / 1 low） | `[历史]` 漏洞数随时间变化，须实时查 |
| 2026-11-09~12 | v1.8.210~214 多轮文档↔代码一致性订正；28 项代码缺陷修复入库 | `[历史]` 见根 CHANGELOG |
| 2026-11-22 | 规范与记忆文档体系化整理：三处互引、时效性/可信度标注、失效信息清单 | `[现行]` `[实测]` |
| 2026-11-25 | 建立 `docs/current/` 现行文档集（L2）并完善使用说明 / 变更记录 / 项目记忆的版本与交叉引用 | `[现行]` `[实测]` |
| 2026-11-30 | 第 86 轮代码审查整改：ping 1.5s 超时 + 拒绝 `-` 前缀、PID 4~65535、`.bak` 可回滚替换写、日志去 `unwrap`、10 屏 `screen-root` 标识、新增 `check_semantic_ids.mjs`；版本 bump 1.8.218 | `[历史]` 已被后续版本取代 |
| 2026-12-06 | 建立单一版本源机制：根 `VERSION` 唯一权威，`version_sync.mjs` 同步构建元数据 / 双锁文件 / 站点 / 原型 / 现行文档头，`check_version_consistency.mjs` 全槽位门禁；规范落 `docs/standards/versioning.md`；CI run `47631695913` 四 job 全绿 | `[现行]` `[实测]` |
| 2026-12-07 | 第 96 轮 PR-02：`sm-ui` 宿主能力落盘（托盘 / 单实例 / 窗口状态 / exe 图标与版本资源）；根 `Cargo.lock` 离线更新；新建 `docs/STATE.md` 为跨轮状态唯一入口 | `[现行]` `[代码核实]`（Rust 待 CI） |
| 2026-12-21 | 第 97 轮：全量静态审查（code-reviewer 对 Rust 扫描 0 文件，结果作废）；发布切 `sm-ui`、提权接线、覆盖率 job、token / 诊断 / 取消语义修复；报告 `reports/code-review-2026-12-21.md` | `[现行]` `[代码核实]`（Rust / GUI / UAC 待 CI） |

## 6. 历史档案索引（按时间线，可检索）

> 这些文件是**时间线档案**，保留原貌不改；结论以 §1~§4 为准。时效列仅供回溯时判断。

| 档案 | 主题 | 时效 |
| ---- | ---- | ---- |
| [2026-09-08](2026-09-08.md) | CI strict-inference、架构 grilling Q1–Q15、闪退根因、BaseService 契约 | `[历史]` Flutter |
| [2026-09-09](2026-09-09.md) | 闪退重入锁、跨文件重名类型收敛 | `[历史]` Flutter |
| [2026-09-10](2026-09-10.md) | model 值相等、冗余清理、CI --fatal-infos | `[历史]` Flutter |
| [2026-09-11](2026-09-11.md) | wmic 残留、空串首字符陷阱 | `[历史]` 纪律部分沿用 |
| [2026-09-12](2026-09-12.md) | gen-l10n 前置校验 | `[历史]` Flutter job 已删 |
| [2026-09-13](2026-09-13.md) | 原型 Fluent 重构、i18n 首批 | `[历史]` |
| [2026-09-14](2026-09-14.md) | 门禁脚本引入、SEC-001~010 安全回归 | `[历史]` 门禁思想沿用 |
| [2026-09-15](2026-09-15.md) | release/pages 工作流建立、分组键语义 | `[历史]` 框架沿用 |
| [2026-10-01](2026-10-01.md) | docs 归位、`docs/standards/` 建立 | `[历史]` 结构沿用 |
| [2026-10-04](2026-10-04.md) | GA4 环境变量化、伪 i18n 删除 | `[历史]` GA 方案有效 |
| [2026-10-05](2026-10-05.md) | 规范对齐、main.dart God object 首拆 | `[历史]` Flutter |
| [2026-10-07](2026-10-07.md) | **虚假成功反模式、三态契约、安全红线源头** | `[历史]` 原则仍有效（§3） |
| [2026-10-09](2026-10-09.md) | 进程白名单按完整名判定（防伪装） | `[历史]` 红线仍有效（§3） |
| [2026-10-10](2026-10-10.md) | 静默错误方向比错误数值更危险 | `[历史]` 纪律仍有效 |
| [2026-10-12](2026-10-12.md) | 验证护栏级别缺口、未评估≠未测得 | `[历史]` 纪律仍有效 |
| [2026-10-13](2026-10-13.md) | release 分组键订正、推送受阻 | `[历史]` 分组键现行 |
| [2026-10-14](2026-10-14.md) | v1.8.x 任务 24/24 完成 | `[历史]` Flutter |
| [2026-10-15](2026-10-15.md) | Rust 立项、Tauri 2 定案、双栈 CI | `[历史]` 部分决策现行（§5） |
| [2026-10-16](2026-10-16.md) | M-01 验证阻塞记录 | `[历史]` |
| [2026-10-17](2026-10-17.md) | M-06~M-24 实现、M-24 删 Flutter 栈 | `[历史]` 架构决策现行 |
| [2026-10-18](2026-10-18.md) | 发布策略定案、高频 bump 观察 | `[规划]` 发布未执行 |
| [2026-10-19](2026-10-19.md) | 第 27 轮「cargo 1.99 存在」 | `[失效]` 被后续多轮推翻 |
| [2026-10-20](2026-10-20.md) | 推翻第 27 轮；C-1 自启项跨 hive 误删 | `[历史]` 缺陷修复有效 |
| [2026-10-22](2026-10-22.md) | PID 复用 TOCTOU 误杀修复 | `[历史]` 修复模式沿用 |
| [2026-10-23](2026-10-23.md) | code-reviewer 技能 Rust 假阴性；cargo 全门禁曾绿 | `[历史]` 假阴性结论有效 |
| [2026-10-27](2026-10-27.md) | 缺 Win10 SDK 致 LNK1181 | `[历史]` 以 §4 当前环境为准 |
| [2026-10-28](2026-10-28.md) | 大文件门禁重建、漏洞数 2 | `[历史]` 漏洞数须实时查 |

**automations 记忆（按相关性排序）**

| 档案 | 覆盖轮次 / 任务 | 相关性 |
| ---- | --------------- | ------ |
| [24dd82d5…/memory.md](automations/24dd82d5-e396-493b-a110-7248b4b21835/memory.md) | code-reviewer 自动化主力实例，最新第 58 轮（10-31） | `[现行]` 最相关 |
| [d1fe77b2…/memory.md](automations/d1fe77b2-ad30-40ef-a090-0240f88ccf31/memory.md) | 并行实例，最新第 56 轮（10-30）；**记录 `src/` 为空、前端未落地的关键订正** | `[现行]` 重要事实源 |
| [0a139461…/memory.md](automations/0a139461-9c0b-4836-a8ed-ff5166eb071c/memory.md) | 早期实例，止于第 28 轮（10-20） | `[历史]` 轮次已被接管 |

## 7. 已失效信息清单（勿再引用）

| 失效结论 | 现行事实 |
| -------- | -------- |
| Rust + Tauri 2 + **React/TS 前端**，`src/` 有 React 18/TS/Vite | 前端从未落地（10-24 实证 `src/` 空），纯 Rust Iced `crates/sm-ui` |
| 版本已推送至 **v1.8.179**、发布日切 **v2.0.0** | 当前 v1.8.225；v2.0.0 仍为 `[规划]` 未执行 |
| 版本权威源 = `Cargo.toml`，10 个展示位 | 权威源 = 根 `VERSION`；构建元数据 / 双锁文件 / 站点 / 原型 / 现行文档头自动同步 |
| CI **单 job** 含前端 `npm ci`/`tsc`/`eslint`/`vitest` | `build.yml` 四 job，纯 Rust 门禁 + 宿主 + Node 门禁脚本 |
| 本机「有 cargo / 无工具链 / cargo 全绿」等反复声明 | 以 §4 当前实测为准：cargo 可用、**缺 Windows SDK、链接结论归 CI** |
| Zustand 弃用改 `useSyncExternalStore`、react-router-dom v7 | 前端整体删除，规则无意义 |
| Dependabot **5 个漏洞**（1 high / 4 moderate） | 曾报 2 个（1 moderate / 1 low）；须实时查，不引用历史数字 |
| 覆盖率 ≥85% / ≥80% 为已生效门禁 | 当前**无覆盖率门禁**（目标态，`tasks.md` PR-13） |
| MIT 许可证 | GPL-2.0-only |
| 版本权威源 `pubspec.yaml` | 根 `Cargo.toml [workspace.package].version` |
| `develop` 分支为开发主干 | `main` 唯一主干 |

## 8. 已知限制与后续待办 `[现行]`

> 与 [`docs/tasks.md`](../../docs/tasks.md) §A.1 / §B 同源；此处仅作跨会话速查，**不维护第二份任务状态**，新增 / 完成任务一律先改 `docs/tasks.md`。

**已知限制（发布准入 6 项未达标，G-2 已缓解、G-4 基本达成）**：

- **G-1 · P0 发布阻断**：`release.yml` / `build.yml windows-app` 打包的是过渡宿主 `src-tauri/sysmaster-tauri.exe`（静态 `site/` 落地页），主线 Iced 10 屏 `sm-ui` 从未进入发布产物。`RELEASE_READY=none`。`[代码核实]`
- **G-3 · P0**：`sm-elevate::run_elevated` 仍为占位 Err，宿主 `--elevated` 分发未接线；应用内提权不可视为可用。`[代码核实]`
- **G-5**：无覆盖率门禁、无 GUI 冒烟 / E2E 屏级回归。`[代码核实]`
- **G-6**：偏好与窗口状态已改为「`.tmp` → 旧文件转 `.bak` → 新文件就位」的可回滚替换（第 86 轮 `fs_atomic.rs`），但无 `schema_version`、无并发锁、无迁移单测，双实例仍可能写覆盖。`[代码核实]`
- **G-7**：仅 zip + SHA256，无 Authenticode 签名 / 安装卸载 / 回滚。`[代码核实]`
- **G-8**：`README.md` 仍有「提权代理」「勾选清空回收站」「CPU 频率 / 页面文件 / 实时速率」等过度承诺，需统一标 🚧。`[代码核实]`
- **运行边界**：CPU 温度 / GPU 指标 / Ping 恒为未接入；日志查看与空闲维护调度未接真实来源；`EVENT_CHANNELS` 4 项中仅 `clean:progress` / `largefile:progress` 有 emit。`[代码核实]`
- **验证边界**：本机 Windows SDK 仅有 `arm64` 导入库、缺 `x64/kernel32.lib`，`cargo check` 报 `LNK1181`；链接类 build / clippy / test 均无法得出可信结论，以 CI 为准。`[实测]`

**后续待办（执行口径唯一来源）**：

- 任务与验收：`docs/tasks.md` §B 最小模块 `PR-01`~`PR-34`（P0 阻断 / P1 高 / P2 中 / P3 低）；发布准入见 §A.1。
- 优化方案与背景：`docs/current/07-optimization.md`（O-01~O-12），不新增独立任务编号。
- 用户与接口文档：`docs/current/README.md` 索引；文档修订流程见 `docs/ARCHIVE.md §6`。
- 变更记录：根 `CHANGELOG.md`（权威）+ `docs/docs-changelog.md`（文档明细）。

## 9. 与规范文档的引用关系

- **本文件 → 规范**：§3 引用 [`AGENTS.md §0`](../../docs/openspec/AGENTS.md) 与 [`project_rules.md §4`](../rules/project_rules.md)；§4 引用 [`standards/README.md`](../../docs/standards/README.md) §6 门禁约定。
- **规范 → 本文件**：[`project_rules.md`](../rules/project_rules.md) 头部与 §7、[`standards/README.md`](../../docs/standards/README.md) §1 均链接回本文件。
- **一致性维护**：三处任一修订，须校验对侧链接可达、术语一致（纯 Rust / Iced 0.14 / 四 job CI / 三语 i18n / 权威版本）与失效清单同步。
