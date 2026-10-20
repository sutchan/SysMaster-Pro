# 代码审查与安全性审查报告 · 第 28 轮

- **日期**：2026-10-20
- **审查基准版本**：v1.8.185 → 修复后 **v1.8.186**
- **审查范围**：`crates/`（sm-core / sm-sys / sm-elevate / sm-app，Rust）+ `src-tauri/`（Tauri 宿主）+ `src/`（React/TS）+ `scripts/`（node 护栏）
- **审查方式**：全量人工逐文件阅读 + 门禁实跑 + 修复逻辑的独立执行验证
- **本轮结论**：发现 **7 项**（严重 2 / 重要 4 / 一般 1），**已修 6**，登记 1

---

## 0. 验证边界（务必先读）

### 0.1 本机能验证什么、不能验证什么

| 通道 | 本轮实测 | 结论 |
| :-- | :-- | :-- |
| `node scripts/check_version_consistency.mjs` | `15 个检查项的全部展示位均为 v1.8.185`，exit 0 | ✅ 真实通过 |
| `node scripts/check_large_files.mjs` | `扫描 87 个源文件，已知债 0 个`，exit 0 | ✅ 真实通过 |
| `node scripts/check_workflows.mjs` | 见 §5 | ✅ 真实通过 |
| `npm ci --dry-run` | `added 71 packages, removed 72...`，exit 0 | ✅ 锁文件同步（第 27 轮「npm ci 失败」为**已过期结论**） |
| `build/_audit_changed.cjs`（结构自检） | 10 个改动文件 `U+FFFD=0 depth=0` | ✅ 结构未破 |
| `build/_verify_ping_fix.cjs` / `_verify_dedup_fix.cjs` | 9 + 4 组用例全PASS，exit 0 | ✅ 修复逻辑已执行验证 |
| `cargo fmt/clippy/build/test` | **本机无 Rust 工具链**（第 10 次确认：`/c/Users/admin/.cargo` 不存在，`which cargo` 无命中） | ❌ **无法验证** |
| `tsc` / `vitest` / `eslint` | UNC 网络盘下不可用 | ❌ **无法验证** |

> ⚠️ **本轮所有 Rust 改动（8 个文件）未经编译验证。** 结构自检只能证明括号/字符串/注释配平，
> **不能**证明类型正确、借用检查通过、windows-rs 0.62 API 签名匹配。
> ⇒ **首次 CI 运行方为真正判定点**，不得以「本地全绿」背书。

### 0.2 第 27 轮记载的订正

`docs/tasks.md` 文件头（第 27 轮）记载「`/c/Users/Admin/.cargo/bin` 下 cargo/rustc 1.99.0 实际存在」
并据此声称「rust 侧已全绿」。**本轮实测该结论不成立**：

```
$ ls /c/Users/admin/.cargo/bin/   → 无此目录
$ which cargo rustc               → 无命中
$ /c/Users/admin/.cargo/bin/cargo.exe --version → No such file or directory
```

Windows 路径大小写不敏感，`Admin` 与 `admin` 是同一路径。⇒ **第 22 轮「本机无工具链」的记载正确，
第 27 轮的「已推翻」是误判**。同理，第 27 轮「`npm ci` 失败（缺 @rolldown/pluginutils/esbuild 0.28.2）」
经本轮 `npm ci --dry-run` 实测**不成立**（exit 0）。

---

## 1. 严重问题（2 项，均已修）

### C-1 · 自启项「禁用」存在**跨hive 数据丢失 + 还原成错误程序**

**位置**：`crates/sm-sys/src/startup/registry.rs`（读侧）、`registry_write.rs`（写侧）

**成因（两个缺陷叠加）**：

1. **读侧丢hive**：旧 `read_reg_run_value` 声明了三元组 `(hive, sub)`，循环却写作
   `for (_hive, sub) in keys` —— `hive` 被显式丢弃；而底层 `reg_string_in` **恒定读 HKLM**。
   文件里甚至留着一句注释替它开脱：「reg_string_in 仅按 sub 读（hive 未参与，历史逻辑如此）」。
   ⇒所谓「按 hive 区分来源」**从未成立过**。
2. **写侧三处齐删**：禁用时先取上述（错误来源的）值做备份，随后把
   HKCU / HKLM / HKLM\WOW6432Node **三处 Run 的同名值一并删除**。

**可复现的危害**：

| 场景 | 旧行为 | 后果 |
| :-- | :-- | :-- |
| 禁用一个 HKCU 自启项，HKLM 恰有同名值 | 备份进备份键的是 **HKLM 那条的路径**，HKCU 的真实路径**从未被保存**；随后三处齐删 | HKCU 启动命令**永久丢失**，且备份里存的是**另一个程序的路径** ⇒ 点「启用」会**恢复并启动错误的程序** |
| 禁用一个 HKCU 自启项，HKLM 无同名值 | `read_reg_run_value` 返回 `None` ⇒ 报「未在 Run 中找到此自启项」 | **根本禁不掉** |
| 三处存在同名值 | 一次禁用连带删掉另外两个 hive 的启动项 | 无关软件被静默禁用开机启动 |

**修复**（新增 `startup/run_hive.rs` 把「来源 hive」提升为一等类型）：

- id 由 `reg:<name>` 改为 **`reg:<TAG>\<name>`**（TAG ∈ `HKCU` / `HKLM` / `HKLM64`），
  同名项在三处 hive 下不再互相覆盖；
- 读侧 `read_run_value_with_hive` **真正按 hive 打开对应根键**逐个读取，返回 `(hive, 值)`；
- 写侧**只备份与删除该项实际所在 hive 的那一个值**，绝不触碰其他 hive 的同名值；
- 备份键值名带 TAG（`HKLM64\Foo`）⇒ 备份**可逆**、跨 hive 不冲突；
- 顺带把 `reg_string_in` 由 `pub(crate)` **降回模块私有** —— 一个「无 hive 参数的读法」
  不应再被跨模块复用，这正是本缺陷的传播路径。

**附带修正（同一处）**：`delete_value` 原把「键打开失败」一律当失败，而调用方据此判定
「删除失败 ⇒ 回滚备份」。于是「Run 键本就不存在」这一正常情形会连带把刚写入的备份也删掉，
**禁用静默失效**。现以 `ERROR_FILE_NOT_FOUND` / `ERROR_PATH_NOT_FOUND` 视作已删除（幂等删除）。

### C-2 · ping 低延迟回显**整条失配**，本机测速恒显示「未接入」

**位置**：`crates/sm-sys/src/metrics/ping.rs::parse_ping_ms`

**成因**：标记写死为 `时间=` / `time=` / `Time=`，**必须紧跟等号**。而 Windows 在延迟极低时
回显的是 `时间<1ms` / `time<1ms` —— **根本没有等号** ⇒ `find` 三个标记全部落空 ⇒ 返回 `None`。

> 缺陷的讽刺之处：**越是低延迟的目标（本机回环、同网段网关，恰恰是最常见的测速目标）
> 越测不出数值**，与功能语义相反。第 7 轮曾修过一次同类问题（`时间=` 中文匹配），
> 但只覆盖了等号形态，未覆盖 `<` 形态。

**修复**：① 标记去掉「必须紧跟 `=`」的假设；② 标记后若为 `<`（小于某值语义）直接判0；
③ 其余情况跳过非数字分隔符后取首段数字（兼容 `时间=14ms` / `time=4.2ms`）。

**验证**（`build/_verify_ping_fix.cjs` 实跑，9 组用例 exit 0）：

```
PASS | 来自 127.0.0.1 的回复: 时间<1ms TTL=64   | 旧=null | 新=0   | 期望=0
PASS | Reply from 127.0.0.1: time<1ms TTL=64   | 旧=null | 新=0   | 期望=0
PASS | 来自 192.168.1.1 的回复: 时间=14ms TTL=64 | 旧=14 | 新=14 | 期望=14
PASS | Reply from 10.0.0.1: ... time=4.2ms ...  | 旧=4   | 新=4| 期望=4
PASS | 往返延迟的估计值为 12 ms（无标记）        | 旧=null | 新=null | 期望=null
防造数确认（无标记文本仍为 null）: PASS
```

---

## 2. 重要问题（4 项，均已修）

### I-1 · 网络速率在32 位计数器回绕时输出天文数字

**位置**：`crates/sm-sys/src/metrics/network.rs::sample_network`

`dwInOctets` / `dwOutOctets` 是**每接口的 u32 累计字节计数器**，流量超过 4 GiB 即回绕。
旧实现先把各接口 u32 **提升累加为 u64**，再做 `i2 - i1`：一旦某接口在两次采样间回绕，
累加和变小 ⇒ `u64` 相减**下溢** ⇒ debug 版 panic、release 版回绕成天文数字
（界面显示 `18446744073709 MB/s`）。

**修复**：`read` 改为保留**每接口原始 u32 计数器**（不在此处跨接口累加——累加后再相减
无法区分「某接口回绕」与「总量下降」），逐接口用 `saturating_sub` 求增量。
**已知口径**：单轮恰好跨 4 GiB 的大流量接口本轮少计一次，属可接受误差。

### I-2 · 服务类自启项被**静默丢弃**（读不到 ImagePath 的全部消失）

**位置**：`crates/sm-sys/src/startup/mod.rs::list_startup_items`

去重键仅为 `path`。而服务项常无 `ImagePath`（`path` 为**空串**）⇒ 所有读不到 ImagePath 的服务
共享同一个空串键，`retain` 只留下第一条 ⇒ **其余服务项被静默丢弃**，
UI 上服务数远少于实际，且无任何报错。

**验证**（`build/_verify_dedup_fix.cjs` 实跑）：

```
输入 7 条（3 个空路径服务 + 1 正常服务 + 2 跨源同路径 + 1 真重复）
旧实现保留 3 条 ->["svc:Aaa","svc:Ddd","reg:HKCU\X"]      ← 丢了 svc:Bbb / svc:Ccc
新实现保留 6 条 ->[... 全部保留 ...]
缺陷确认 PASS / 修复确认 PASS / 真重复仍去重 PASS / 跨源同路径不再误合并 PASS
```

**修复**：去重键改为「类型 + 路径 + id」联合键 —— 路径为空时按 `id` 区分（不因同为空串互相吞并）；
路径非空时保持原有同路径合并行为。

### I-3 · 跨源同路径自启项被误合并，开关无法定位来源

同一 `path` 的注册表项与文件夹项（`.lnk`）在去重时被合并为一条。但两者的 `id` 前缀不同
（`reg:` / `lnk:`），开关据此分派到完全不同的实现 ⇒ 合并后**其中一项永远无法被单独开关**。

已随 I-2 一并修复（去重键纳入 `item_type`）。

### I-4 · `Cargo.lock` 工作区状态**回退**，且**升版后成员版本必须同步**

**这是本轮最需要说清的一条**：`Cargo.lock` 与 `src-tauri/Cargo.lock` 的**已提交版本是正确的**
（`sm-elevate` = 1.8.185 且已正确声明 `getrandom 0.3.4`），但**工作区里两份锁文件被回退到了
旧状态**（`sm-*` 停在 1.8.182 / 1.8.167，`sm-elevate` 缺 `getrandom` 依赖）。
若就此提交，`cargo build --locked` / `cargo test --locked` 会因锁文件与清单不符而**直接失败**。

已用 `git checkout --` 还原为已提交的正确状态。

**另一处（本轮升版引入，必须同步处理）**：升版到 v1.8.186 后，两份锁文件内记录的
workspace 成员版本（`sm-app`/`sm-core`/`sm-elevate`/`sm-sys`）仍是 1.8.185，
与 `Cargo.toml` 的 1.8.186 不一致 ⇒ **`--locked` 同样会失败**。
已同步 7 处（根锁 4 + 宿主锁 3），`getrandom 0.3.4` 条目保持完好。

> ⚠️ **第 27 轮遗留的隐性风险**：`check_version_consistency.mjs` **不校验 `Cargo.lock`**，
> 因此「锁文件内成员版本未随升版更新」这类问题**不会被现有门禁发现**，
> 只有 CI 的 `--locked` 会红。建议后续把锁文件成员版本纳入该门禁的检查项。

> ⚠️ **本轮在此犯错并已纠正，记录如下**：初查时只看了工作区文件，误判为「清单新增 getrandom
> 但锁文件未同步」，遂写脚本批量改锁文件、把清单 `getrandom` 由 `0.3` 改成 `0.4`。
> 该脚本的捕获组有误，在锁文件里产出了非法 TOML（`version = "1.8.185"` 后多出一个 `"`）。
> **`git diff` 复核暴露了真相**：已提交版本本来就是对的。遂 `git checkout` 还原，
> 并把清单改回 `getrandom = "0.3"`。⇒ **又一次印证第 22 轮纪律：批量改写脚本自称成功不可采信，
> 必须用 `git diff` / 独立校验器复核「原本是什么样」。**
>
> **第二个坑（假绿灯）**：修锁文件的脚本首版用 `/^name = "sm-..."$/` 匹配，
> 但本仓库锁文件是 **CRLF**，`$` 锚点在 `\r` 前不匹配 ⇒ 匹配数静默为 0，
> 脚本却打印「(无改动)」且「自检失败数: 0」**以 exit 0 退出**——一个完美的假绿灯。
> 第二版显式处理 `\r?`，并在自检里**断言「找到的块数 > 0」**，否则判FAIL。
> ⇒ **纪律：自检脚本必须先证明「它确实找到了目标」，再证明「目标已正确」。**

---

## 3. 一般问题（1 项，登记未修）

### G-1 · 自启项枚举未含「计划任务」源，UI 不得误标四源齐全

`startup/mod.rs` 文件头已如实声明该缺口，且 `CollectList` 的 message 明确写「计划任务未接入」。
**处理**：属已知且已如实披露的缺口，不重复登记为缺陷；实现它需 COM `ITaskService`，
建议单独立项。

---

## 4. 安全性审查

### 4.1 逐项复核既有安全契约（SEC-001~012）

| 契约 | 状态 | 本轮复核结论 |
| :-- | :-- | :-- |
| 命令注入 0 容忍 | ✅ 保持 | `ping` 目标经 `Command::arg` 独立传入，无拼接；清理走 `SHFileOperationW` 结构化 API |
| 回收站软删白名单 | ✅ 保持 | 仅 `%TEMP%` / `%WINDIR%\Temp`，经 `FOF_ALLOWUNDO` 可还原 |
| 提权白名单前缀越界（SEC-011） | ✅ 保持 | `validate.rs` 已加分隔符边界校验（`...\TempEvil` 不再命中 `...\Temp`） |
| 提权 token 熵源（SEC-012） | ✅ 保持 | 已用 `getrandom`（OS CSPRNG，256-bit），且 fail-closed：CSPRNG 失败返回空 token，`verify` 恒false |
| 服务名/参数校验 | ✅ 保持 | `ensure_service_name` 仅允许 `[A-Za-z0-9_-]`；`ensure_zero_or_one` 仅 0/1 |

### 4.2 本轮新发现的安全问题

#### S-1（重要）· 自启项「禁用」可导致**以错误程序替换用户启动项**（已修）

C-1 的安全含义：备份键里存的是**另一个 hive 的同名值的路径**。用户点「启用」后，
系统会把**错误的可执行路径**写入 Run 键并在下一次开机时**执行它**。
这不只是数据丢失，而是**攻击面**：只要能在 HKLM 侧种下一个与 HKCU 项同名的值
（HKLM 写需管理员，但安装器/捆绑软件常以管理员运行），就能诱导本工具把该路径
迁移到 HKCU Run 并使其获得**当前用户身份的开机自启**。

修复后：备份与还原都绑定到**确定的单一 hive**，不再跨 hive 取值。

#### S-2（一般）· 提权白名单的 env 展开失败时会**放行字面量路径**（登记未修）

`validate.rs::expand_env` 在 `TEMP` / `WINDIR` / `SYSTEMDRIVE` 任一缺失时，
`%TEMP%` 会**原样保留**。此时 `ensure_whitelisted_path` 拿字面量 `"%TEMP%"` 去和
同样未展开的白名单前缀比较 —— **两者相等，首字符检查也通过** ⇒ 形如
`%TEMP%\anything` 的路径会被判定为「在白名单之内」而放行。

- **实际风险低**：字面量 `%TEMP%\x` 在文件系统里几乎不可能真实存在，
  且后续 `SHFileOperationW` 会失败；三个环境变量在正常 Windows 会话中恒存在。
- **但违反 fail-closed 原则**：环境变量取不到时应当**拒绝**，而非用未展开字面量继续比较。
- **建议修法**：`expand_env` 返回 `Option<String>`，任一 `%VAR%` 未命中即返回 `None`，
  `ensure_whitelisted_path` 遇 `None` 直接 `Err`。
- **未在本轮修的原因**：该文件属安全红线，改动应与 `runas` 接线同批进行并单独验证，
  不宜与本轮的 hive 重构混在一起。

### 4.3 未发现的问题（阴性结论）

- 未发现硬编码凭据、token、口令；
- 未发现 `unsafe` 块之外的多余内存不安全操作（`RegOpenKeyExW` 等均配 `RegCloseKey`，
  `OpenProcess` / `CreateToolhelp32Snapshot` 均由 `ScopeClose` RAII 守卫）；
- 未发现前端 `dangerouslySetInnerHTML` / `eval` / `innerHTML` 注入面；
- `site/` 为零依赖静态页，GA ID 走环境变量注入且有正则校验。

---

## 5. 门禁实跑结果

| 门禁 | 命令 | 结果 |
| :-- | :-- | :-- |
| 版本一致性 | `node scripts/check_version_consistency.mjs` | ✅ 15/15 = v1.8.186，exit 0 |
| 大文件 | `node scripts/check_large_files.mjs` | ✅ 扫描 88 文件，已知债 0，exit 0 |
| 工作流结构 | `node scripts/check_workflows.mjs` | ✅ exit 0 |
| 结构/编码自检 | `node build/_audit_changed.cjs .` | ✅ 10 文件全绿，exit 0 |
| ping 修复验证 | `node build/_verify_ping_fix.cjs` | ✅ 9 用例 + 2 回归断言，exit 0 |
| 去重修复验证 | `node build/_verify_dedup_fix.cjs` | ✅ 4 断言，exit 0 |

**大文件门禁在本轮实际拦下了一次自身违规**：我最初把注册表读写三件套 + 开关策略 + 单测
都塞进 `registry_write.rs`，达 270 行 ⇒ 门禁报「新增超限文件（清单外）」并阻断。
遂按职责拆为 `run_hive.rs`（来源 hive 类型）、`reg_io.rs`（读写原语）、
`registry_write.rs`（仅开关策略）三个文件，各 99 / 87 / 163 行。
⇒ **门禁对 Rust 目录确已生效**（第 22 轮 I-1 的修复得到实证）。

---

## 6. 文件改动清单

| 文件 | 改动 |
| :-- | :-- |
| `crates/sm-sys/src/metrics/ping.rs` | 修C-2（标记去等号假设 + `<` 语义 + 4 条单测） |
| `crates/sm-sys/src/metrics/network.rs` | 修 I-1（按接口 u32 + `saturating_sub`） |
| `crates/sm-sys/src/startup/run_hive.rs` | **新增**：RunHive 类型（tag/from_tag/run_subkey/root_key）+ 3 单测 |
| `crates/sm-sys/src/startup/reg_io.rs` | **新增**：注册表读写原语（含 `delete_value` 幂等语义修正） |
| `crates/sm-sys/src/startup/registry.rs` | 修 C-1（读侧按 hive 精确读；id 带 TAG） |
| `crates/sm-sys/src/startup/registry_write.rs` | 修 C-1（写侧仅动本 hive；备份可逆；删除失败回滚）+ 4 单测 |
| `crates/sm-sys/src/startup/mod.rs` | 修 I-2/I-3（去重键）+ 注册 `reg_io`/`run_hive` 子模块 |
| `crates/sm-sys/src/startup/service.rs` | 改用 `reg_io::set_dword_value` |
| `crates/sm-sys/src/hardware/mod.rs` |移除 `reg_string_in` 的 `pub(crate)` 再导出 |
| `crates/sm-sys/src/hardware/registry.rs` | `reg_string_in` 降为模块私有 + 文件头说明 |
| `Cargo.lock` / `src-tauri/Cargo.lock` | 还原工作区回退 + 同步 7 处 workspace 成员版本至 1.8.186 |
| `CHANGELOG.md` / `docs/tasks.md` / `MEMORY.md` / `.workbuddy/memory/2026-10-20.md` | 文档与记忆同步 |

---

## 7. 未完成 / 待外部条件

| 项 | 阻塞原因 |
| :-- | :-- |
| **8 个 Rust 文件的编译验证** | 本机无 Rust 工具链（第 10 次确认）⇒ **CI 首次运行方为判定点** |
| S-2 提权白名单 env 展开 fail-open | 建议与 `runas` 接线同批单独验证 |
| G-1 计划任务源枚举 | 需 COM `ITaskService`，建议单独立项 |
| `end_process` 能力仍未接入 | 第 22 轮已把「虚假成功」改为**如实回报未接入**（不再谎报），但功能本身仍缺失；本轮未实现，因新增 IPC 命令需连带改契约清单 + 单测 +宿主注册，且同样无法本地验证 |
| 覆盖率 ≥85%（M-21）、Dependabot、v2.0.0 发布 | 均待 CI |

---

## 8. 给下一轮的建议顺序

1. 🔴 **先看 CI 结论**：本轮 8 个 Rust 文件的结构自检 ≠ 编译通过。重点看
   `sm-sys` 的 `native` 侧（新模块 `run_hive`/`reg_io` 与既有 windows-rs 调用）。
2. 🔴 若 CI 报 `reg_io.rs` / `run_hive.rs` 相关错误，注意 `HKEY` 是否实现 `Copy`/
   `windows::core::PCWSTR::from_raw(wide(..).as_ptr())` 的临时生命周期（`wide()` 返回
   `Vec<u16>`，`as_ptr()` 借用临时值——现有代码沿用同一写法，若 0.62 收紧借用需统一改写）。
3. 修 S-2（提权白名单 fail-open），与 `runas` 接线同批。
4. 决定 `end_process`：要么真正实现（改 12→13 条命令契约 + 三侧同步），
   要么在 UI 上明确标注该能力未接入并隐藏按钮，避免长期挂一个必然失败的操作。
5. M-21 覆盖率 → Dependabot → v2.0.0。