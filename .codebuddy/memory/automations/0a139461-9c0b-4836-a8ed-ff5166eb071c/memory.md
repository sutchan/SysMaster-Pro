# 自动化执行记忆：代码审查与安全审查

- **automationId**: `0a139461-9c0b-4836-a8ed-ff5166eb071c`
- **任务**: 读 `docs/tasks.md` 执行未完成任务 + 全面代码审查 + 安全审查 + 自动修复 + 更新规范文档与记忆库

---

## 执行结果（2026-10-20，v1.8.186，第 28 轮）

- 产出报告 `docs/code_review/code-review-2026-10-20-round28.md`
- **7 项（严重 2 / 重要 4 / 一般 1），已修 6，登记 1**；新增单测 11 条
- 版本 v1.8.185 → **v1.8.186**（15 个展示位全绿）

---

## 🔴 头号发现：第 27 轮的两个「推翻」结论本身是错的

| 第 27 轮声称 | 第 28 轮复测（三重确认） |
| :-- | :-- |
| `Admin\.cargo\bin` 下 cargo 1.99.0 **实际存在**，「rust 侧已全绿」 | ❌ 路径不存在（`ls` 无此目录 / `which cargo` 无命中 / `cargo.exe --version` 报 No such file） |
| `npm ci` 失败（缺 @rolldown/pluginutils、esbuild 0.28.2） | ❌ `npm ci --dry-run` **exit 0** |

**根因**：Windows 路径大小写不敏感，`C:\Users\Admin\.cargo` 与 `C:\Users\admin\.cargo`
是**同一路径** —— 第 27 轮把「不存在」当「存在」。

⇒ **第 22 轮「本机无工具链」正确，第 27 轮误判。**
⇒ 已连续两轮出现「用不可复现的探测推翻可复现的实测」。**新纪律：推翻既有结论必须贴出
可复现命令 + 其输出；探测前先 `ls` 确认路径真实存在，不要只 `which`。**

---

## 本轮修的 4 个真实缺陷

| 编号 | 问题 |
| :-- | :-- |
| **C-1** | **自启项「禁用」跨 hive 误删 → 数据丢失 + 还原成错误程序**。读侧 `read_reg_run_value` 声明 `(hive, sub)` 却丢弃 hive（`for (_hive, sub) in keys`），底层恒读 HKLM；写侧随后把 HKCU/HKLM/WOW6432Node **三处 Run 同名值一并删除**。⇒ 禁用 HKCU 项时备份的是 HKLM 同名值的路径、HKCU 真实启动命令被永久删除、还原时写入**另一个程序的路径**；HKLM 无同名值时根本禁不掉。**安全含义（S-1）**：能在 HKLM 侧种同名值即可诱导把任意路径迁到 HKCU Run 获得用户态开机自启 |
| **C-2** | **ping 低延迟回显整条失配**。标记写死 `时间=`/`time=`/`Time=`（必须紧跟等号），而低延迟回显是 `时间<1ms`（无等号）⇒ 三标记全落空 ⇒ **本机/网关测速恒显示「未接入」**，越低延迟越测不出，与功能语义相反 |
| **I-1** | **网络速率 32 位计数器回绕下溢**。`dwInOctets/dwOutOctets` 是每接口 u32，旧实现跨接口累加为 u64 后相减 ⇒ 回绕即下溢（release 输出天文数字 MB/s，debug panic） |
| **I-2/I-3** | **服务类自启项静默丢弃 + 跨源同路径误合并**。去重键仅 `path`，服务常无 ImagePath（空串）⇒ 共享同一空串键、`retain` 只留第一条；跨源合并后其中一项永远无法单独开关 |

修法要点：新增 `startup/run_hive.rs`（RunHive 一等类型）+ `startup/reg_io.rs`（读写原语）；
id 改 `reg:<TAG>\<name>`；读写只动本 hive；备份键值名带 TAG 使其可逆；
`delete_value` 改幂等；`hardware::reg_string_in` 由 `pub(crate)` 降回私有（它是缺陷传播路径）。

---

## 本轮自身的 3 次失误（全在「怎么验证 / 怎么改」）

| # | 失误 | 发现途径 |
| :-- | :-- | :-- |
| 1 | **误判锁文件漂移并批量改坏它**：只看工作区（未看 HEAD），误判「清单加 getrandom 但锁未同步」，写脚本改两份锁 + 把清单 `0.3`→`0.4`；脚本捕获组有误产出**非法 TOML**（`version = "..."` 后多一个 `"`） | **`git diff`** 暴露：已提交版本本来就对，是**工作区**被回退了 → `git checkout` 还原 |
| 2 | **CRLF 假绿灯**：修锁脚本用 `/^name = "sm-..."$/`，锁文件是 CRLF ⇒ `$` 锚点不匹配 ⇒ 匹配数静默为 0，脚本却打印「(无改动)」+「自检失败数: 0」并 **exit 0** | 手工 `grep -A2` 与脚本结果矛盾 |
| 3 | ping 修复第一版方向错：以为问题在「数字前缀 `<`」，实为**标记 `时间=` 找不到 `时间<`** ⇒ 修完仍返回 None | 自证脚本实跑 FAIL |

> **纪律 1（补第 22 轮）**：判断「漂移」前必先 `git show HEAD:<file>` 对照 —— 工作区可能是未提交的回退。
> **纪律 2（新）**：自检脚本必须先证明「**它确实找到了目标**」，再证明「目标已正确」；
> 匹配数为 0 要判 FAIL，不能判过。第二版已加「块数 >= 期望值」断言。
> **纪律 3（新）**：仓库锁文件是 **CRLF**，所有匹配/改写脚本必须处理 `\r`。

---

## 门禁实证

**大文件门禁实际拦下本轮自身违规**：初版 `registry_write.rs` 270 行 ⇒ 报「新增超限文件（清单外）」
并阻断 ⇒ 拆为 `run_hive.rs`(99) / `reg_io.rs`(87) / `registry_write.rs`(163)。
**⇒ 第 22 轮 I-1「大文件门禁根本没扫 Rust」的修复，本轮获得实证。**

**升版也被独立门禁抓一次**：我的升版脚本漏了第 15 项（Tauri 窗口标题），
`check_version_consistency.mjs` 报「Tauri 窗口标题版本实际 1.8.185」⇒ 补正后 15/15 通过。

---

## 实跑通过的验证（全部不经管道直接取码）

| 脚本 | 结果 |
| :-- | :-- |
| `check_version_consistency.mjs` | 15/15 = v1.8.186, exit 0 |
| `check_large_files.mjs` | 87 文件、已知债 0, exit 0 |
| `check_workflows.mjs` | 3 文件, exit 0 |
| `npm ci --dry-run` | exit 0 |
| `build/_audit_changed.cjs` | 10 文件 `U+FFFD=0 depth=0`, exit 0 |
| `build/_verify_ping_fix.cjs` | 9 用例 + 2 回归断言, exit 0 |
| `build/_verify_dedup_fix.cjs` | 4 断言, exit 0 |
| `build/_sync_lock_version.cjs` | 7 处版本同步 + 块数断言, exit 0 |

## ⚠️ 未闭合的验证缺口（最高优先级）

**本轮 8 个 Rust 文件改动全部未经编译验证**（本机无工具链，第 10 次确认；
UNC 下 `tsc`/`vitest` 亦不可用）。结构自检只证明括号/字符串/注释配平，
**不能**证明类型正确、借用通过、windows-rs 0.62 API 签名匹配。
⇒ **CI 首次运行方为真正判定点。**

---

## 下次执行的建议顺序

1. 🔴 **先看 CI 结论**：重点是新增的 `startup/run_hive.rs`、`startup/reg_io.rs` 与既有
   windows-rs 调用。若报借用/临时值生命周期错误，注意 `PCWSTR::from_raw(wide(..).as_ptr())`
   借用 `Vec`临时值——现有代码沿用同一写法，0.62 若收紧需统一改写。
2. 🔴 **把 `Cargo.lock` 成员版本纳入 `check_version_consistency.mjs`** —— 该门禁**不校验锁文件**，
   所以「升版后锁文件未同步」只能靠 CI `--locked` 发现（太晚）。
3. **SEC-013**（本轮新登记）：`sm-elevate/validate.rs::expand_env` 在环境变量缺失时保留
   `%TEMP%` **字面量**，与同样未展开的白名单前缀相等而**误判放行**。实际风险低但违反
   fail-closed；建议改 `Option` + 失败即拒，与 `runas` 接线同批验证。
4. **`end_process`**：第 22 轮已改为如实回报「未接入」（不再谎报），但功能仍缺。
   需改 12→13 条命令契约 + 三侧同步 + 单测，且无法本地验证 ⇒ 需与 CI 时机协调。
5. M-21 覆盖率 / Dependabot / 切 v2.0.0（均待 CI）。

---

## 其他稳定事实

- **`code-reviewer` skill 连续 11 轮对本项目不可用**：其 `LANGUAGE_MAP` 只有
  `.py/.js/.jsx/.ts/.tsx/.java/.c/.cpp/.h/.hpp/.cs`，**无 `.rs`** ⇒ 本项目（Rust 为主）无法使用。
- `docs/tasks.md` 新增章节用 `Nbis` 命名（本轮用 **§4ter**），不重排既有编号。
- 版本升到 1.8.186 时，**锁文件内 7 处 workspace 成员版本必须同步**，否则 `--locked` 必红。