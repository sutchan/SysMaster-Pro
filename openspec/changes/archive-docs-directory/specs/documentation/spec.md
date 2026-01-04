# ADDED Requirements

### Requirement: 文档存储规范

当`docs` 目录的文件已经完全移动到 `openspec/specs` 目录时，必须将`docs` 目录存储，以确保文档的统一管理�?

#### Scenario: 存储 docs 目录

- **WHEN** 所有`docs` 目录的文件已完成成功移动进入 `openspec/specs` 目录
- **THEN** 将`docs` 目录存储
- **AND** 更新所有引用`docs` 目录的地址，指�?`openspec/specs` 目录
- **AND** 在原 `docs` 目录位置添加说明文件

### Requirement: 存储位置选择

`docs` 目录的存储必须存储在合适的位置，便于后续访问和管理�?

#### Scenario: 选择存储位置

- **WHEN** 创建 `docs` 目录的存�?
- **THEN** 选择在项目根目录或`openspec` 目录下创建`archive` 子目录作为为存储位置
- **AND** 将存储目录名称为 `docs-YYYY-MM-DD`（使用当前日期）
- **AND** 确保存储包含所有`docs` 目录的内�?

### Requirement: 存储说明文件

在原 `docs` 目录位置必须创建 README.md 文件，说明文档已迁移到`openspec/specs` 目录�?

#### Scenario: 查看删除 docs 目录

- **WHEN** 用户访问原`docs` 目录
- **THEN** 他们看到 README.md 文件
- **AND** 文件中说明文档已迁移到`openspec/specs` 目录
- **AND** 提供指向 `openspec/specs` 目录的链�?
- **AND** 说明存储的位置和访问方式

### Requirement: 存储通知

`docs` 目录存储后，必须通知团队成员�?
确保他们了解文档位置的变更�?

#### Scenario: 通知团队成员

- **WHEN** `docs` 目录被存�?
- **THEN** 发送通知给团队成�?
- **AND** 说明文档位置变更
- **AND** 提供新的文档访问方式
- **AND** 说明存储的原因和意义

### Requirement: 存储记录

`docs` 目录的存储决策和过程必须记录在文档更新日志中，便于后续查阅�?

#### Scenario: 记录存储决策

- **WHEN** 做出存储 `docs` 目录的决�?
- **THEN** 在文档更新日志中记录决策过程
- **AND** 记录存储的原因和影响
- **AND** 记录存储的位置和访问方式

## MODIFIED Requirements

### Requirement: 文档管理规范

文档管理规范必须明确说明 `docs` 目录已被存储，所有件统一存储在`openspec/specs` 目录�?€?

#### Scenario: 查看文档管理规范

- **WHEN** 查看文档管理规范
- **THEN** 规范�?�?槑纭  鏄`docs` 目录已被存储
- **AND** 说明文档统一存储在`openspec/specs` 目录
- **AND** 说明文档维护流程

### Requirement: 文档更新流程

文档更新流程必须明确瑕佹眰鍦`openspec/specs` 目录�?�?淮鎶ゆ枃件，不再提及 `docs` 目录�?

#### Scenario: �?�?鍙戜汉鍛樻洿新文�?

- **WHEN** �?�?鍙戜汉鍛橀渶瑕佹洿新文�?
- **THEN** 浠栦滑鎸夌収流程鍦`openspec/specs` 目录�?�?洿新文妗?
- **AND** 涓嶅啀鍦`docs` 目录�?�?繘琛屼慨鏀?
- **AND** 閬靛惊文档管理规�?

### Requirement: 文档瀛樺偍位�?

文档瀛樺偍位置规范必须明确指定鎵 �?有关件统一存储在`openspec/specs` 目录�?�?紝`docs` 目录宸蹭笉鍐嶄綔涓烘椿璺冪殑文档目录�?

#### Scenario: 鏌ユ壘文档瀛樺偍位�?

- **WHEN** �?�?鍙戜汉鍛橀渶瑕佷簡瑙ｆ文档ｅ存储位�?
- **THEN** 浠栦滑鍦�?�?鑼冧腑鎵惧埌明确说明
- **AND** 规范指定文档统一存储在`openspec/specs` 目录
- **AND** 说明 `docs` 目录已被存储

