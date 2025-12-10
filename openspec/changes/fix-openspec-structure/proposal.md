# 变更：修复OpenSpec目录结构

## 原因

当前OpenSpec目录结构与规范存在差异，需要调整以符合标准结构。

## 变更内容

- 移除根目录下的`archive`目录，将其内容移至`changes/archive/`

- 调整`specs/`目录下的结构，确保每个capability目录下有标准的`spec.md`文件

- 重命名或重组specs目录下的文档，使其符合规范

## 影响

- 受影响的规范：所有specs目录下的文档

- 受影响的代码：无
