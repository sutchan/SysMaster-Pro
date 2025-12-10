## ADDED Requirements

### Requirement: 文档统一管理规范

项目规则必须明确指定文档统一存储在 `openspec` 目录中，确保规范与文档的一致性。

#### Scenario: 开发人员查找文档位置规则

- **WHEN** 开发人员需要了解文档存储位置

- **THEN** 他们可以在项目规则中找到明确说明

- **AND** 规则指定文档统一存储在 `openspec` 目录

### Requirement: 文档位置更新

相关文档必须更新，指明文档的新位置。

#### Scenario: 访问 README 中的文档链接

- **WHEN** 查看项目 README.md 文件

- **THEN** 文档链接指向 `openspec/specs` 目录

- **AND** 明确说明文档已迁移到 `openspec` 目录

### Requirement: 文档目录处理

必须决定原 `docs` 目录的处理方式，确保不会造成混淆。

#### Scenario: 处理原 docs 目录

- **WHEN** 考虑原 `docs` 目录的处理方式

- **THEN** 选择保留原目录并添加重定向，或删除原目录

- **AND** 明确通知开发人员文档位置变更

## MODIFIED Requirements

### Requirement: 文档格式规范

文档格式规范必须明确指定文档存储位置为 `openspec` 目录。

#### Scenario: 查看文档格式规范

- **WHEN** 查看文档格式规范

- **THEN** 规范中明确指定文档存储在 `openspec` 目录

- **AND** 说明文档的组织方式

### Requirement: 文档更新流程

文档更新流程必须明确要求在 `openspec` 目录中维护文档。

#### Scenario: 开发人员更新文档

- **WHEN** 开发人员需要更新文档

- **THEN** 他们按照流程在 `openspec/specs` 目录中更新文档

- **AND** 不会在原 `docs` 目录中进行修改
