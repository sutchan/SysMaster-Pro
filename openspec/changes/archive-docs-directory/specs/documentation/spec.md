## ADDED Requirements

### Requirement: 文档存档规范

当 `docs` 目录的文档已经完全嵌入到 `openspec/specs` 目录时，必须将 `docs` 目录存档，以确保文档的统一管理。

#### Scenario: 存档 docs 目录

- **WHEN** 所有 `docs` 目录的文档已经成功嵌入到 `openspec/specs` 目录

- **THEN** 将 `docs` 目录存档

- **AND** 更新所有引用 `docs` 目录的地方，指向 `openspec/specs` 目录

- **AND** 在原 `docs` 目录位置添加说明文件

### Requirement: 存档位置选择

`docs` 目录的存档必须存储在适当的位置，便于后续访问和管理。

#### Scenario: 选择存档位置

- **WHEN** 创建 `docs` 目录的存档

- **THEN** 选择在项目根目录或 `openspec` 目录下创建 `archive` 子目录作为存档位置

- **AND** 将存档命名为 `docs-YYYY-MM-DD`（使用当前日期）

- **AND** 确保存档包含所有 `docs` 目录的内容

### Requirement: 存档说明文件

在原 `docs` 目录位置必须创建 README.md 文件，说明文档已迁移到 `openspec/specs` 目录。

#### Scenario: 查看原 docs 目录

- **WHEN** 用户访问原 `docs` 目录

- **THEN** 他们看到 README.md 文件

- **AND** 文件中说明文档已迁移到 `openspec/specs` 目录

- **AND** 提供指向 `openspec/specs` 目录的链接

- **AND** 说明存档的位置和访问方式

### Requirement: 存档通知

`docs` 目录存档后，必须通知团队成员，确保他们了解文档位置的变更。

#### Scenario: 通知团队成员

- **WHEN** `docs` 目录被存档

- **THEN** 发送通知给团队成员

- **AND** 说明文档位置变更

- **AND** 提供新的文档访问方式

- **AND** 解释存档的原因和意义

### Requirement: 存档记录

`docs` 目录的存档决策和过程必须记录在文档更新日志中，便于后续追溯。

#### Scenario: 记录存档决策

- **WHEN** 做出存档 `docs` 目录的决策

- **THEN** 在文档更新日志中记录决策过程

- **AND** 记录存档的原因和影响

- **AND** 记录存档的位置和访问方式

## MODIFIED Requirements

### Requirement: 文档管理规范

文档管理规范必须明确说明 `docs` 目录已被存档，所有文档统一存储在 `openspec/specs` 目录中。

#### Scenario: 查看文档管理规范

- **WHEN** 查看文档管理规范

- **THEN** 规范中明确说明 `docs` 目录已被存档

- **AND** 指明文档统一存储在 `openspec/specs` 目录

- **AND** 说明文档维护流程

### Requirement: 文档更新流程

文档更新流程必须明确要求在 `openspec/specs` 目录中维护文档，不再提及 `docs` 目录。

#### Scenario: 开发人员更新文档

- **WHEN** 开发人员需要更新文档

- **THEN** 他们按照流程在 `openspec/specs` 目录中更新文档

- **AND** 不再在 `docs` 目录中进行修改

- **AND** 遵循文档管理规范

### Requirement: 文档存储位置

文档存储位置规范必须明确指定所有文档统一存储在 `openspec/specs` 目录中，`docs` 目录已不再作为活跃的文档目录。

#### Scenario: 查找文档存储位置

- **WHEN** 开发人员需要了解文档存储位置

- **THEN** 他们在规范中找到明确说明

- **AND** 规范指定文档统一存储在 `openspec/specs` 目录

- **AND** 说明 `docs` 目录已被存档
