OpenSpec 使用说明
AI 编程助手使用 OpenSpec 进行规范驱动开发的指南�?
## 快速检查清�?
- 搜索现有工作：`openspec spec list --long`，`openspec list`（仅使用 `rg` 进行全文搜索�?
- 确定范围：新功能 vs 修改现有功能
- 选择唯一�?`change-id`：短横线分隔格式，动词开头（`add-`、`update-`、`remove-`、`refactor-`�?
- 创建模板：`proposal.md`、`tasks.md`、`design.md`（仅在需要时），以及每个受影响功能的增量规范
- 编写增量：使�?`## ADDED|MODIFIED|REMOVED|RENAMED Requirements`；每个要求至少包含一�?`#### Scenario:`
- 验证：`openspec validate [change-id] --strict` 并修复问�?
- 请求批准：在提案获得批准之前，不要开始实�?
## 三个阶段工作�?
### 阶段 1：创建变�?
当您需要以下操作时，创建提案：
- 添加功能或能�?
- 进行破坏性变更（API、架构）
- 修改架构或样�?
- 优化性能（重构预期行为）
- 更新安全样式
触发词示例：
- "请我创建一个变更提�?
- "请我规划一个变�?
- "请我创建一个提�?
- "我想创建一个规范提�?
- "我想创建一个规�?
清晰匹配指南�?
- 包含以下之一：`proposal`、`change`、`spec`
- 结合以下之一：`create`、`plan`、`make`、`start`、`help`
跳过提案的情况：
- 错误修复（恢复预期行为）
- 编写错误、格式、注释修�?
- 依赖更新（非破坏性）
- 配置修改
- 现有行为的测�?
**工作�?*
1. 查看 `openspec/project.md`、`openspec list` �?`openspec list --specs` 以了解当前上下文件�?
2. 选择唯一的动词开�?`change-id`，并�?`openspec/changes/<id>/` 下创�?`proposal.md`、`tasks.md`、可选的 `design.md` 和规范增量�?
3. 使用 `## ADDED|MODIFIED|REMOVED|RENAMED Requirements` 构建规范增量，每个要求至少包含一�?`#### Scenario:`�?
4. 执行 `openspec validate <id> --strict` 并在分享提案前解决所有问题�?
### 阶段 2：实现变�?
将这些步骤作�?TODO 跟踪并依次完成�?
1. **阅读 proposal.md** - 了解要构建的内容
2. **阅读 design.md**（如果存在）- 了解技术解决方�?
3. **阅读 tasks.md** - 获取实现清单
4. **按顺序实现任�?* - 按顺序完�?
5. **确认完成** - 在更新状态之前，确保 `tasks.md` 中的每一项都已完�?
6. **更新清单** - 完成所有工作后，将每项任务设置�?`[x]`，以清晰反映实际情况
7. **等待批准** - 在提案经过审核和批准之前，不要开始实�?
### 阶段 3：完成变�?
提交后，创建独特�?PR 来：
- �?`changes/[name]/` 移动�?`changes/archive/YYYY-MM-DD-[name]/`
- 如果功能发生变化，更�?`specs/`
- 对于仅工作变更，使用 `openspec archive <change-id> --skip-specs --yes`（始终明确传递变�?ID�?
- 执行 `openspec validate --strict` 以确保完成的变更通过验证
## 执行任何任务之前
**上下文件检查清单：**
- [ ] 阅读 `specs/[capability]/spec.md` 中的相关规范
- [ ] 检�?`changes/` 中的待处理变更是否存在冲�?
- [ ] 阅读 `openspec/project.md` 以了解范�?
- [ ] 执行 `openspec list` 查看活跃变更
- [ ] 执行 `openspec list --specs` 查看现有功能
**创建规范之前�?*
- 始终检查功能是否已存在
- 优先修改现有规范，而不是创建重复项
- 使用 `openspec show [spec]` 查看当前状�?
- 如果请求不明确，在创建框之前提出 1-2 个明确问�?
### 搜索指南
- 查找规范：`openspec spec list --long`（或用于脚本�?`--json`�?
- 查找变更：`openspec list`（或已弃用但仍可用的 `openspec change list --json`�?
- 显示详情�?
  - 规范：`openspec show <spec-id> --type spec`（使�?`--json` 进行处理�?
  - 变更：`openspec show <change-id> --json --deltas-only`
- 全文搜索（使�?ripgrep）：`rg -n "Requirement:|Scenario:" openspec/specs`
## 快速开�?
### CLI 命令
```bash
# 基本命令
openspec list                  # 列出活跃变更
openspec list --specs          # 列出规范
openspec show [item]           # 显示变更或规�?
openspec validate [item]       # 验证变更或规�?
openspec archive <change-id> [--yes|-y]   # 提交后归档（添加 --yes 用于非交互式执行�?
# 项目管理
openspec init [path]           # 初始�?OpenSpec
openspec update [path]         # 更新说明文件
# 交互模式
openspec show                  # 提示选择
openspec validate              # 批量验证模式
# 调试
openspec show [change] --json --deltas-only
openspec validate [change] --strict
```
### 命令标记
- `--json` - 机器可读输出
- `--type change|spec` - 消除项目歧义
- `--strict` - 全面验证
- `--no-interactive` - 禁用提示
- `--skip-specs` - 归档时不更新规范
- `--yes`/`-y` - 跳过确认提示（非交互式归档）
## 目录结构
```
openspec/
├── project.md              # 项目定义
├── specs/                  # 当前事实 - 已构建的内容
�?  └── [capability]/       # 单个聚焦功能
�?      ├── spec.md         # 要求和上下文
�?      └── design.md       # 技术设�?
├── changes/                # 提案 - 应构建的内容
�?  ├── [change-name]/
�?  �?  ├── proposal.md     # 原因、内容、影�?
�?  �?  ├── tasks.md        # 实现清单
�?  �?  ├── design.md       # 技术解决方案（可选；参考规范）
�?  �?  └── specs/          # 增量变更
�?  �?      └── [capability]/
�?  �?          └── spec.md # ADDED/MODIFIED/REMOVED
�?  └── archive/            # 已完成变�?
```
## 创建变更提案
### 决策�?
```
新请求？
├── 修复维护规范行为的错误？  �?直接修复
├── 编写错误/格式/注释�? �?直接修复
├── 新功�?能力�? �?创建提案
├── 破坏性变更？  �?创建提案
├── 架构变更�? �?创建提案
└── 不明确？  �?创建提案（更安全�?
```
### 提案结构
1. **创建目录�?* `changes/[change-id]/`（短横线分隔格式，动词开头，唯一�?
2. **编写 proposal.md�?*
```markdown
# 变更�?变更的简要描�?
## 原因
[1-2 句话描述问题/机会]
## 变更内容
- [变更要点列表]
- [破坏性变更标记为 **BREAKING**]
## 影响
- 受影响的规范�?列出功能>
- 受影响的代码�?关键文件/系统>
```
3. **创建规范增量�?* `specs/[capability]/spec.md`
```markdown
## ADDED Requirements
### Requirement: 新功�?
系统必须提供...
#### Scenario: 成功案例
- **WHEN** 用户执行操作
- **THEN** 预期结果
## MODIFIED Requirements
### Requirement: 现有功能
[完整修改后的要求]
## REMOVED Requirements
### Requirement: 旧功�?
**原因�?*<为什么删�?
**迁移�?*<如何处理>
```
如果多个功能受到影响，请�?`changes/[change-id]/specs/<capability>/spec.md` 下创建多个增量文�?- 每个功能一个�?
4. **创建 tasks.md�?*
```markdown
## 1. 实现
- [ ] 1.1 创建数据库架�?
- [ ] 1.2 实现 API 端点
- [ ] 1.3 添加前端组件
- [ ] 1.4 编写测试
```
5. **在需要时创建 design.md�?*
如果满足以下任何条件，则创建 `design.md`；否则省略：
- 跨域变更（多个服�?模块）或新架构样�?
- 新的外部依赖或重大数据类型变�?
- 安全性、性能或扩展�?
- 从技术解决方案中受益的样�?
最小化 `design.md` 模板�?
```markdown
## 上下文件
[背景、动机、利益相关]
## 目标 / 非目�?
- 目标：[...]
- 非目标：[...]
## 决策
- 决策：[内容和理由]
- 考虑的替代方案：[选项 + 理由]
## 风险 / 影响
- [风险] �?缓解措施
## 迁移计划
[步骤、回滚]
## 未解决问�?
- [...]
```
## 规范文件格式
### 关键：场景样�?
**正确**（使�?`#### 标题`）：
```markdown
#### Scenario: 用户登录成功
- **WHEN** 提供有效凭证
- **THEN** 返回 JWT 令牌
```
**错误**（不要使用项目符号或斜体）：
```markdown
- **Scenario: 用户登录**  �?
**Scenario**: 用户登录     �?
### Scenario: 用户登录      �?
```
每个要求必须至少有一个场景�?
### 要求格式
- 使用 SHALL/MUST 表示规范性要求（避免使用 should/may，除非有意非规范性）
### 增量操作
- `## ADDED Requirements` - 新功�?
- `## MODIFIED Requirements` - 修改的行�?
- `## REMOVED Requirements` - 已弃用的功能
- `## RENAMED Requirements` - 名称变更
标题匹配使用 `trim(header)` - 避免空格�?
#### 何时使用 ADDED �?MODIFIED
- ADDED：引入可以作为独立要求的新功能或子功能。当变更首次出现时（例如，添�?"新的命令配置"），优先使用 ADDED，而不是修改现有要求的定义�?
- MODIFIED：修改现有要求的行为、假设或验收标准。始终完全更新要求内容（标题 + 所有场景）。归档器将用您提供的内容替换整个要求；部分增量会丢失之前的详细信息�?
- RENAMED：仅当名称修改时使用。如果您还修改了行为，请使用 RENAMED（名称）�?MODIFIED（内容）引入新名称�?
常见陷阱：使�?MODIFIED 添加新重点而不包含之前的完整更新要求内容（标题 + 所有场景）。这会导致归档时丢失细节。如果您没有明确修改现有要求，请�?ADDED 下添加新要求�?
正确编写 MODIFIED 要求�?
1) �?`openspec/specs/<capability>/spec.md` 中找到现有要求�?
2) 复制整个要求块（�?`### Requirement: ...` 到其上下文）�?
3) 将其粘贴�?`## MODIFIED Requirements` 下，并编辑以反映新行为�?
4) 确保标题文本完全匹配（修剪空格），并保持至少一�?`#### Scenario:`�?
RENAMED 示例�?
```markdown
## RENAMED Requirements
- FROM: `### Requirement: Login`
- TO: `### Requirement: User Authentication`
```
## 错误排除
### 常见错误
**"Change must have at least one delta"**
- 检�?`changes/[name]/specs/` 存在 .md 文件
- 验证文件有操作前缀：`# ADDED Requirements`
**"Requirement must have at least one scenario"**
- 检查场景使�?`#### Scenario:` 格式�? 个空�?
- 不要使用项目符号或斜体作为场景标�?
**意外上下文解析错�?*
- 明确格式要求：`#### Scenario: Name`
- 调试：`openspec show [change] --json --deltas-only`
### 验证提示
```bash
# 始终使用严格模式进行全面验证
openspec validate [change] --strict
# 测试增量解析
openspec show [change] --json | jq '.deltas'
# 检查特定要�?
openspec show [spec] --json -r 1
```
## 快速路径脚�?
```bash
# 1) 探索当前状�?
openspec spec list --long
openspec list
# 可选全文搜索：
# rg -n "Requirement:|Scenario:" openspec/specs
# rg -n "^#|Requirement:" openspec/changes
# 2) 选择变更 ID 并创建框
CHANGE=add-two-factor-auth
mkdir -p openspec/changes/$CHANGE/{specs/auth}
printf "## 原因\n...\n\n## 变更内容\n- ...\n\n## 影响\n- ...\n" > openspec/changes/$CHANGE/proposal.md
printf "## 1. 实现\n- [ ] 1.1 ...\n" > openspec/changes/$CHANGE/tasks.md
# 3) 添加增量（示例）
cats > openspec/changes/$CHANGE/specs/auth/spec.md << 'EOF'
## ADDED Requirements
### Requirement: 双因素验�?
用户必须在注册过程中提供第二个因素�?
#### Scenario: 需�?OTP
- **WHEN** 提供有效凭证
- **THEN** 需�?OTP 验证
EOF
# 4) 验证
openspec validate $CHANGE --strict
```
## 多功能示�?
```
openspec/changes/add-2fa-notify/
├── proposal.md
├── tasks.md
└── specs/
    ├── auth/
    �?  └── spec.md   # ADDED: 双因素验�?
    └── notifications/
        └── spec.md   # ADDED: OTP 邮件通知
```
auth/spec.md
```markdown
## ADDED Requirements
### Requirement: 双因素验�?
...
```
notifications/spec.md
```markdown
## ADDED Requirements
### Requirement: OTP 邮件通知
...
```
## 最佳实�?
### 优先简�?
- 默认少于 100 行新代码
- 单文件实现，直到证明不足
- 无明确理由避免使用框
- 选择可靠、成功的样式
### 复杂性触发因�?
仅在以下情况下添加复杂性：
- 性能数据显示当前解决方案太差
- 具体规范要求�?1000 用户�?100MB 数据�?
- 多个需要协调的完成用例
### 优雅引用
- 使用 `file.ts:42` 格式表示代码位置
- 将规范引用为 `specs/auth/spec.md`
- 链接相关变更�?PR
### 功能命名
- 使用动词-名词：`user-auth`、`payment-capture`
- 每个功能单一用�?
- 10 分钟可理解规�?
- 如果描述需�?AND"，则拆分
### 变更 ID 命名
- 使用短横线分隔格式，简短且描述性：`add-two-factor-auth`
- 优先使用动词开头前缀：`add-`、`update-`、`remove-`、`refactor-`
- 确保唯一性；如果已被使用，添�?`-2`、`-3` �?
## 工具选择指南
| 任务 | 工具 | 原因 |
|------|------|-----|
| 按样式搜索文�?| Glob | 快速样式匹�?|
| 搜索代码内容 | Grep | 优化的正则搜�?|
| 读取特定文件 | Read | 直接文件访问 |
| 探索未知范围 | Task | 多步骤协�?|
## 错误恢复
### 变更冲突
1. 执行 `openspec list` 查看活跃变更
2. 检查重复规�?
3. 与变更所有者协�?
4. 考虑合并提案
### 验证失败
1. 使用 `--strict` 标记执行
2. 检�?JSON 输出以获取完整信�?
3. 验证规范文件格式
4. 确保上下文格式正�?
### 缺少上下文件
1. 先阅�?project.md
2. 检查相关规�?
3. 查看最近的完成
4. 请求澄清
## 快速参�?
### 区域指示�?
- `changes/` - 已提议，尚未构建
- `specs/` - 已构建和提交
- `archive/` - 已完成变�?
### 文件用�?
- `proposal.md` - 原因和内�?
- `tasks.md` - 实现步骤
- `design.md` - 技术解决方�?
- `spec.md` - 要求和行�?
### CLI 要点
```bash
openspec list              # 进化如何�?
openspec show [item]       # 查看详情
openspec validate --strict # 是否正确�?
openspec archive <change-id> [--yes|-y]  # 标记完成（添�?--yes 用于自动化）
```
记住：规范是事实。变更是提案。保持它们同步�?
## 项目特定规范
### 代码规范
- **Dart 代码规范**�?
  - 缩进使用 2 个空�?
  - 每行不超�?80 个字�?
  - 方法参数超过 3 个时，每行一个参�?
  - 类名使用大驼峰命名法（UpperCamelCase�?
  - 方法名、函数名使用小驼峰命名法（lowerCamelCase�?
  - 私有方法/变量以下划线开�?
  - 布尔变量以is/has开�?
  - 常量使用全大写加下划�?
- **Flutter 代码规范**�?
  - 无状态组件使�?`StatelessWidget` 后缀
  - 有状态组件使�?`StatefulWidget` 后缀
  - 组件状态类使用下划线开头，与组件类名对�?
  - 优先使用 `Column` �?`Row` 进行布局
  - 避免嵌套过深（建议不超过 5 层）
### 项目结构
```
lib/
├── config/            # 配置文件
├── main.dart          # 应用入口
├── models/            # 数据模型
├── modules/           # 功能模块
├── pages/             # 页面组件
├── providers/         # 状态管�?
├── screens/           # UI 屏幕
├── services/          # 服务�?
├── utils/             # 工具�?
└── widgets/           # UI 组件
```
### 状态管�?
- 简单状态使�?`setState`
- 中型状态使�?`Provider`
- 复杂状态使�?`Riverpod`
### 测试规范
- 测试类型：单元测试、集成测试、Widget 测试
- 测试文件命名�?
  - 单元测试文件：`模块名_test.dart`
  - 集成测试文件：`模块名_integration_test.dart`
  - Widget 测试文件：`组件名_widget_test.dart`
- 核心模块测试覆盖�?> 80%
### Git 工作�?
- 主分支：main（稳定版），开发分支：develop
- 功能分支：feature/功能名称
- Bug 修复分支：bugfix/问题描述
- 提交信息格式：`[类型] 简短描述`
- 类型包括：feat（新功能）、fix（修复）、docs（文件）、style（样式）、refactor（重构）、test（测试）、chore（构建过程或辅助工具变动�?
### 文件规范
- 所有模块必须有对应的文件文件（位于 docs/ 目录下）
- 文件必须包含：如何、功能特点、API 说明、使用示�?
- 文件使用 Markdown 格式编写
- 代码修改后必须同时更新文�?
- 文件必须包含版本信息和更新日�?
- 重要变更必须记录�?CHANGELOG.md �?

