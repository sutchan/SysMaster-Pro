# 变更：将 docs 目录文件存档到 openspec 合适目录

## 原因

根据检查，`openspec/specs` 目录已经包含了与 `docs` 目录完全相同的文档结构和内容。为了确保文档的统一管理，避免开发人员在不同目录中维护文档造成不一致性，建议将 `docs` 目录的所有文件存档到 `openspec` 目录下的合适位置。

## 变更内容

- 将 `docs` 目录的所有文件存档到 `openspec/archive/docs` 目录

- 保留 `docs` 目录作为过渡，但添加说明文件指引到 `openspec/specs`

- 更新项目规则，明确所有文档统一存储在 `openspec/specs` 目录

- 确保存档文件保持原有的目录结构和内容

## 影响

- 受影响的规范：文档管理规范

- 受影响的代码：可能有引用 `docs` 目录的配置文件或脚本

- 文档维护：开发人员将统一在 `openspec/specs` 目录中维护文档

## 存档计划

1. 在 `openspec` 目录下创建 `archive` 目录

2. 在 `archive` 目录下创建 `docs` 子目录

3. 将 `docs` 目录的所有文件复制到 `openspec/archive/docs` 目录

4. 在原 `docs` 目录添加 README.md 说明文件

5. 更新项目规则，明确文档存储位置

6. 通知团队成员文档管理变更
