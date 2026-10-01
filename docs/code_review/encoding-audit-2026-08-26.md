# 项目编码审计报告 (Encoding Audit Report)

- **审计日期**: 2026-08-26
- **项目版本**: v1.8.40
- **审计范围**: 全仓库文本文件（.dart/.md/.yaml/.yml/.json/.arb/.html/.css/.js/.ts/.txt/.ps1/.cjs/.mjs/.gitignore/.toml/.workspace/.cpp/.h）
- **审计方法**: 基于字节级别的 UTF-8 解码校验、BOM 检测、GBK 误存启发式、双重编码（Mojibake）检测、换行符一致性检测

## 审计结论

**项目编码状态健康，无乱码文件。** 所有文本文件均为合法 UTF-8 编码，不存在 GBK 误存或双重编码损坏。唯一发现的格式类隐患为**部分文件换行符（CRLF/LF）混用**，属低风险格式一致性问题，不影响内容正确性。

## 检测项明细

| 检测项 | 结果 | 说明 |
|--------|------|------|
| 扫描文件总数 | 294 | 覆盖全部文本扩展名 |
| 非法 UTF-8 字节 | 0 | 无文件含无效 UTF-8 序列 |
| UTF-8 BOM（非 C++） | 0 | 已全部为无 BOM UTF-8 |
| UTF-8 BOM（C++/H） | 0 | `windows/runner/*` 当前无 BOM，构建正常 |
| GBK 误存（中文被当 GBK） | 0（有效） | 4 个疑似文件均为误报（见下） |
| 双重编码 Mojibake | 0（有效） | 4 个疑似文件均为误报（见下） |
| 换行符混用（CRLF+LF） | 19 | 见下，低风险格式隐患 |
| 纯 CRLF 文件数 | 152 | 仓库主流换行风格为 CRLF |

## 疑似项复核（均为误报，非乱码）

以下文件触发了 GBK 误存 / 双重编码启发式，但经人工核验均为**正常 UTF-8 文件**：

| 文件 | 触发原因 | 实际状态 |
|------|----------|----------|
| `.trae/skills/openspec-explore/SKILL.md` | 纯英文内容，`han(u)<10` 命中阈值 | 正常英文 UTF-8 技能文件，无中文 |
| `lib/l10n/app_ar.arb` | 阿拉伯语，非 ASCII 字符被 GBK 解码误判为中文码点 | 正常阿拉伯语 UTF-8 |
| `lib/l10n/app_ko.arb` | 韩语（谚文），同上 | 正常韩语 UTF-8 |
| `lib/l10n/app_ru.arb` | 俄语（西里尔），同上 | 正常俄语 UTF-8 |

> 启发式原理：非中文语言文件（阿拉伯/韩/俄）的合法非 ASCII 字符在 GBK 解码后会落入 CJK 码点区间，被误判为"中文"。这些文件实际 UTF-8 解码正常，无乱码。

## 换行符混用清单（CRLF + LF 混排）

以下 19 个文件同时包含 CRLF 与 LF 换行符，跨平台协作或 CI 时易产生 diff 噪声：

**ARB 本地化文件（11 个）**
- `lib/l10n/app_ar.arb`、`app_de.arb`、`app_en.arb`、`app_es.arb`、`app_fr.arb`、`app_ja.arb`、`app_ko.arb`、`app_pt_BR.arb`、`app_ru.arb`、`app_zh.arb`、`app_zh_TW.arb`

**Dart 源文件（7 个）**
- `lib/modules/performance_monitor.dart`
- `lib/modules/startup_manager.dart`
- `lib/modules/system_hardware_io_query.dart`
- `lib/modules/system_os_query.dart`
- `lib/modules/system_perf_query.dart`
- `lib/utils/command_result.dart`

**文档（1 个）**
- `docs/development/developer-guide.md`
- `docs/standards/architecture-spec.md`

## 修复建议

### 已确认无需处理
- 所有文件均为合法 UTF-8，无乱码，无需转码。
- 无 BOM 文件，无需去除 BOM。
- GBK / Mojibake 疑似项均为误报，文件正常。

### 可选优化（低风险，非必须）
1. **统一换行符**：对 19 个混用文件执行换行符规范化（统一为仓库主流的 CRLF，或按 `.gitattributes` 的 `text=auto` 归一化）。可通过 `dart format` 或编辑器批量转换为 LF 后由 git 归一化。
2. **ARB 文件一致性**：11 个 ARB 文件换行混用，建议统一（arb 由 `flutter gen-l10n` 生成，规范化后可避免生成 diff 噪声）。

## 历史修复记录（本次审计前已完成）

- 2026-08-25：批量去除 90 个非 C++ 文本文件的 UTF-8 BOM（当时相对工作区有效；当前 HEAD 已为无 BOM 状态）。
- 全仓库经 UTF-8 解码校验无乱码文件。

---

**审计人**: AI 编码助手
**下次审计建议**: 在引入外部/第三方文件（如复制的文档、生成的代码）后触发，或纳入 CI 的编码检查步骤。
