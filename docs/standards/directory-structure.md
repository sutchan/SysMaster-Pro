# 目录结构优化方案

> 版本：1.0 ｜ 更新日期：2026-10-01 ｜ 扫描基线：工作树实际状态（2026-09-15 起）
> **状态（2026-10-05）**：本提案已于 2026-10-01 执行完毕，结论已沉淀至 `docs/INDEX.md`（重构后目录树）与 `docs/standards/README.md`（规范地图）。本文保留为历史留痕，不再作为现行规范；剩余 P2-2/P2-3 若再次启动目录调整，请基于 INDEX 现行结构评估。
> 本文替代 2026-08 版本的《目录结构优化建议》，原建议中「pages→screens 合并」「models 统一管理」「docs 分层」等已在 v1.8.116 前后执行完毕，此处只标注结论并追加本轮剩余问题。

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**；Rust 重写已完成并切换（当前 v1.8.189，[tasks.md §0](../tasks.md) M-24），本文 v1.8.x（Flutter/Dart）部分已转为历史归档（仅供回溯）。

> **v2.0 目标结构**见 [tasks.md §0.1](../tasks.md)（`src/` 前端 + `crates/` Cargo workspace）；下文各结构图保留为 **v1.8.x 现状/历史留痕**，v2.0 切换后按 §0.1 收口。

---

## 1. 扫描基线

| 维度 | 实测 |
|------|------|
| lib/*.dart | 270 文件 / 35,366 行（`lib/l10n/` 已于 v1.8.145 移除，不再计入生成代码） |
| test/*.dart | 32 文件（unit 30 / fixture 2），widgets 与 screens 覆盖为 0 |
| docs/*.md | 80 文件（11 个子目录 61 + 根目录散落 19） |
| docs/openspec/*.md | 15 文件（AGENTS / README / specs×13） |
| 其他展示目录 | prototype/ 5、site/ 5、web/ 5（合计 22 文件） |
| 根目录条目 | 26 项（其中 9 项为临时产物、3 个空日志） |

> **执行状态（2026-10-01 已落地）**：P0 全部处理完毕；P1 已执行（docs 归位、目录索引改名 `README.md`、新建 `docs/standards/`、`docs/README.md`→`INDEX.md`、`docs/CHANGELOG.md`→`docs-changelog.md`）；P2 中 P2-1（拆 3 个超长文件）与 P2-4（`.trae` 并入）已执行，P2-2/P2-3 未动。

## 1.1 执行后的结构（2026-10-01）

```
SysMaster-Pro/
├─ lib/{main,main_screen,main_bootstrap}.dart
│  └─ models/ modules/ providers/ screens/ services/ theme/ utils/ widgets/
├─ docs/
│  ├─ INDEX.md  ROADMAP.md  docs-changelog.md   ← 索引级文档（docs 根只保留这三个）
│  ├─ architecture/ build/ code_review/ design/ development/ features/
│  │  installation/ operations/ standards/ technical/ testing/ user-guide/
│  └─ 各子目录 README.md 为分类索引（原 spec.md，消除与 openspec 同名歧义）
├─ docs/openspec/      ← 仅 13 个真实规范 spec.md（AGENTS/README/specs×13）
├─ prototype/ site/ web/ windows/ scripts/ test/
└─ 根目录：README.md CHANGELOG.md LICENSE pubspec.yaml
           analysis_options.yaml .gitignore .gitattributes .metadata
           .github/ .idea/ .trae/ .workbuddy/ SysMaster-Pro.code-workspace
```

---

## 2. 问题清单（按优先级）

### P0 — 立即清理（零风险 / 已处理部分）

| # | 问题 | 证据 | 建议动作 |
|---|------|------|---------|
| P0-1 | 根目录 5 个调试脚本 + 3 个空日志 + 1 个空标记文件 | `_mk_config.py`、`_patch_l10n2.mjs`、`_resolve_deps.py`、`_resolved_deps.json`、`_update_arb.mjs`、`fb.log`、`fberr.log`、`pubget.log`、`.dart_version_check.txt`；`git status --ignored` 显示全部被 ignore，且全仓库 `.md/.yml/.mjs` 中**零引用** | 删除；`.gitignore` 追加 `*.log` 与 `_*.py`/`_*.mjs`/`_*.json` 兜底 |
| P0-2 | 工作区残留未提交状态 | `git status` 有 6 项 M（build.yml / CHANGELOG.md / README.md / about_screen.dart / app.js / pubspec.yaml）+ 5 项未跟踪（pages.yml、release.yml、docs/build/ci-cd.md、docs/tasks.md、scripts/extract_release_notes.mjs） | 一次性提交「chore: 目录清理与版本同步」，避免下次扫描继续漂移 |
| P0-3 | `docs/development/development-tasks.md`（220 行任务清单）与 `docs/development/remove-demo-data-tasklist.md`（85 行）在工作树被**误删且未提交** | `git status` 曾显示 ` D`；被 CHANGELOG.md、docs/build/ci-cd.md 引用（注：两文件已于 2026-10-29 最终删除，任务追踪统一至 tasks.md §0.6，本行原引用同步清理） | **已执行** `git checkout --` 恢复（22,223 B / 5,110 B）；2026-10-29 最终删除 |
| P0-4 | 空目录 `build/`（Flutter 构建残留） | 工作树存在、git 不跟踪、无内容 | 删除或加入 `.gitignore` 显式忽略 |
| P0-5 | 历史遗留 `assets/`、`data/` 已从仓库消失 | `git ls-tree HEAD` 无此两项；pubspec 无 `assets:` 段，lib/test 中零 `assets/` 引用 | 无需恢复（已确认无残留引用），仅作记录 |

### P1 — 结构性整理（git mv 可回滚，需同步引用）

| # | 问题 | 现状 | 建议 |
|---|------|------|------|
| P1-1 | **docs 根目录散落 19 个 md** | `ARCHITECTURE.md`、`ROADMAP.md`、`project.md`、`tasks.md`、`tech_stack.md`、`ci-cd.md`、`prototype_consistency_checklist.md`、`README.md`、`CHANGELOG.md` 及各「XX 规范.md」平铺在 docs/ 根 | 按主题归位：架构类→`docs/architecture/`；开发/构建类→`docs/development/`；测试规范→`docs/testing/`；**新建 `docs/standards/` 收纳全部规范文档**（命名与代码风格、国际化L10n、数据模型与状态管理、文档格式、错误处理与日志、UI组件设计、模块详细设计、项目架构、测试规范、文档格式规范、目录结构优化建议） |
| P1-2 | **两套 `spec.md` 同名冲突** | `docs/*/spec.md` 共 11 个（architecture/build/code_review/design/development/features/installation/operations/technical/testing/user-guide），`docs/openspec/specs/*/spec.md` 共 13 个 | 明确分工并写进 `docs/INDEX.md`：docs/openspec/ = 变更提案（change workflow 产物，只读参考）；docs/ = 项目长期文档。docs 侧统一改名 `<area>-spec.md`，消除同名歧义 |
| P1-3 | **两个 README / 两个 CHANGELOG 混淆** | 根 `README.md`（项目入口）+ `docs/INDEX.md`（文档导航，198 行）；根 `CHANGELOG.md`（应用版本变更，121 KB）+ `docs/docs-changelog.md`（文档文件更新日志，350 行） | `docs/INDEX.md` → `docs/INDEX.md`（导航索引）；`docs/docs-changelog.md` → `docs/docs-changelog.md` |
| P1-4 | 中英混排命名 | docs 子目录内中文名文档 20+（开发规范、架构设计、安装说明、内存清理模块…）与 `component_library.md` 等英文名并存 | 采用「英文文件名 + 首行中文大标题」统一：中文文档重命名为 `xxx-cn.md` 或按 P1-1 归入对应子目录时统一用英文文件名、正文保留中文标题 |
| P1-5 | 文档版本号滞后 | `docs/INDEX.md` 仍标 1.8.89（根 README 已 1.8.138） | 统一由 `scripts/check_version_consistency.mjs` 覆盖 docs 展示位，或去掉「文档版本」字段只保留「对应应用版本」 |

### P2 — 代码组织（涉及 import 改动，建议独立提交）

| # | 问题 | 证据 | 建议 |
|---|------|------|------|
| P2-1 | 仍有 3 个手写文件超 200 行（v1.8.116 拆分遗漏） | `lib/modules/system_cleaner_optimizer_optimize_mixin.dart` 217、`lib/screens/system_info_parts.dart` 208、`lib/modules/startup_manager_query_mixin.dart` 207 | 沿用既有 `part`/`part of` + mixin 惯例拆分（与 `system_cleaner_clean_mixin.dart` 等一致） |
| P2-2 | `lib/modules/` 与 `lib/services/` 职责边界模糊 | modules 内含 `maintenance_task_service.dart`、`scheduled_task_service.dart`、`log_manager.dart`（实为 service），而 services/system 下又有 `settings_service.dart` | 明确定位：modules = 业务编排层（组合多个 service），services = 原子能力（IO/系统命令/状态读写）。本次不建议物理搬迁（影响 50+ import），先在 `docs/architecture/README.md` 写清分层规则 |
| P2-3 | 测试目录与源码不完全镜像 | test 下有 models/modules/providers/services/security/utils，无 widgets/screens/theme | 长期目标：补 widget 测试（T-08/T-09 欠账） |
| P2-4 | 两套 AI IDE 配置并存 | `.trae/rules` + `.trae/skills/openspec-*`；`.codebuddy` 已 symlink 到 `.workbuddy`（+memory/skills/review/design-engine） | 按既定约定将 `.trae` 内容并入 `.workbuddy/skills/`，再把 `.trae` 建为指向 `.workbuddy` 的 junction/symlink |
| P2-5 | 四个「展示类」目录边界不清 | `prototype/`（HTML 原型）、`site/`（Pages 落地页产物）、`web/`（Flutter web 平台目录）、`docs/openspec/`（规范提案） | 不需要合并，但需在 `docs/INDEX.md` 的导航表逐项写明用途与维护者，避免新人误改 |

---

## 3. 目标结构

```
SysMaster-Pro/
├─ .github/workflows/            # CI/CD（3 条流水线）
├─ docs/
│  ├─ INDEX.md                   # ← 原 docs/INDEX.md（文档导航）
│  ├─ docs-changelog.md          # ← 原 docs/docs-changelog.md（文档更新日志）
│  ├─ README/ ARCHITECTURE/ ROADMAP/ project/ tasks/ tech_stack/
│  ├─ architecture/ design/ development/ testing/ operations/
│  ├─ features/ installation/ user-guide/ technical/ build/ code_review/
│  └─ standards/                 # 新增：全部规范文档集中收纳
│     ├─ naming-conventions.md      # 原 命名与代码风格规范.md
│     ├─ l10n-standard.md           # 原 国际化(L10n)规范.md
│     ├─ state-management.md        # 原 数据模型与状态管理规范.md
│     ├─ doc-format.md              # 原 文档格式规范.md
│     ├─ error-handling.md          # 原 错误处理与日志规范.md
│     ├─ ui-component-spec.md       # 原 UI组件设计规范.md
│     ├─ module-design-spec.md      # 原 模块详细设计规范.md
│     ├─ architecture-spec.md       # 原 项目架构规范.md
│     ├─ testing-standard.md        # 原 测试规范.md
│     └─ directory-structure.md     # 本文
├─ lib/            （models / modules / providers / screens / services / theme / utils / widgets）
├─ docs/openspec/       （仅保留变更提案，specs/*/spec.md）
├─ prototype/ site/ web/ windows/ assets/
├─ scripts/        （4 个 CI 门禁脚本 + 发布说明提取）
├─ test/
├─ .workbuddy/     （memory / skills / review，.codebuddy 为软链；.trae 随后并入后同样软链）
├─ README.md  CHANGELOG.md  LICENSE  pubspec.yaml
├─ analysis_options.yaml  .gitignore  .gitattributes  .metadata
└─ （不再出现根目录临时脚本、空日志、空目录）
```

---

## 4. 迁移步骤（三阶段，每阶段独立可回滚）

**阶段 A：零风险清理（建议立即执行）**
1. 删除根目录 9 个临时/日志/标记文件 + 空目录 `build/`
2. `.gitignore` 追加 `*.log`、`_*.py`、`_*.mjs`、`_*.json`
3. `git add -A && git commit -m "chore: 清理根目录临时产物与空目录"`
4. 提交 P0-3 已恢复的两个任务清单文档

**阶段 B：文档归位（git mv，保留历史）**
1. 先 `grep -rn "docs/<旧路径>"` 收集全部引用（含 memory、CHANGELOG 历史小节仅作文本保留）
2. 按 P1-1 映射表 `git mv`；重命名的另建 `docs/INDEX.md` 更新链接
3. 重命名 `docs/INDEX.md → INDEX.md`、`docs/docs-changelog.md → docs-changelog.md`
4. `docs/standards/` 整理（可选：同批重命名为英文文件名）
5. 提交后用 `grep -rn "docs/INDEX.md\|docs/docs-changelog.md"` 复核零断链

**阶段 C：代码与技术债（独立分支验证）**
1. P2-1 三个 >200 行文件按 part 惯例拆分 → `dart analyze lib` 需 0 error 0 warning
2. 在 `docs/architecture/README.md` 补「modules vs services 分层规则」章节（不动代码）
3. `.trae` 并入 `.workbuddy` 后建软链

---

## 5. 风险与回滚

- 文档移动：`git mv` 保留提交历史；断链风险通过第 B-1/B-5 步的 grep 复核兜底（**历史 CHANGELOG 小节中的旧路径不改写**，避免篡改版本记录）
- 删除文件：全部处于 `.gitignore` 忽略态且无源码引用，删除等同于清理未入库产物；执行前用 `git ls-files` 二次确认不在跟踪列表
- 代码拆分：仅新增 part 文件 + 主文件加 `part` 指令，不改动任何外部 import（沿用 v1.8.116 已验证的 `part`/`part of` 模式）
- CI 影响：阶段 B 不触碰 CI 门禁；阶段 C 需 `flutter analyze` 通过（CI build.yml 会复跑校验）

---

## 6. 待确认决策点

1. docs 中文文档是否统一改为英文文件名（影响 20+ 文件重命名，也可能反过来更希望保留中文）
2. `docs/standards/` 是否需要独立目录，还是把规范并入现有 development/design/testing 子目录
3. P2-2 的 modules/services 分层：本次只写文档规则，还是同步做物理搬迁
4. `.trae` 是否并入 `.workbuddy`（与已有 `.codebuddy→.workbuddy` 约定一致）
