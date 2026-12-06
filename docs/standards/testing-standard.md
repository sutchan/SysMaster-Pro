# 测试规范（Rust 主线）

**文档版本**: 1.8.225
**更新日期**: 2026-11-09
**作者**: Sut
**对应应用版本**: 1.8.225

> **当前主线：纯 Rust（`crates/` 工作区）**。本文取代 v1.8.x（Flutter/Dart）时代的测试规范。旧版中 `_test.dart` / `flutter test` / `flutter analyze` / Mockito 等表述已作废；行为契约（隔离、按行为命名、核心模块覆盖不达标不合并、缺测返回 `None`）不变。

## 1. 测试目标

- 确保代码质量，减少 bug
- 提高代码覆盖率，确保核心功能被测试
- 支持持续集成（`cargo test` 在 CI 强制），确保变更不破坏现有功能
- 作为文档，说明功能的预期行为

## 2. 测试分类与位置

| 类型 | 位置 | 说明 |
|------|------|------|
| 单元测试 | 同文件 `#[cfg(test)] mod tests` 或同模块私有 | 单个函数 / 结构体 / 纯逻辑，隔离、不依赖外部系统 |
| 集成测试 | `crates/<crate>/tests/*.rs` | 跨模块 / 跨 crate 协作与边界（如 `sm-core/tests/no_frontend_drift.rs` 守卫） |
| 不漂移守卫 | `sm-core/tests/no_frontend_drift.rs` | 拦截 React/TS/Node 前端回流（CI 必过） |
| 原生采集测试 | `#[cfg(feature = "native")]` 下 | `sm-sys` 仅在 `--all-features`（windows-latest）下编译运行 |

> 纯 crate（`sm-core`/`sm-sys` 默认 feature、`sm-app`）可在无 Windows SDK 环境用 `cargo test` 验证；`native` 真实采集测试由 CI `--all-features` 覆盖（见 `build.yml`）。

## 3. 覆盖率要求

- **核心功能模块**（`sm-sys`/`sm-app`/`sm-core` 的采集、校验、编排）：不低于 **80%**
- **非核心模块**：不低于 **60%**
- **新增功能**：必须添加测试用例
- **修复 bug**：必须添加回归测试用例（覆盖触发条件与修复后行为）
- 建议工具：`cargo llvm-cov`（生成 HTML/lcov）；CI 门禁路线图见 `code_review/process.md` §4

## 4. 测试编写规范

### 4.1 命名
- 测试函数 `snake_case`，动词 + 期望：`fn trim_memory_releases_reclaimable()`
- 用 `#[test]` 集合或 `#[cfg(test)]` 内 `mod` 组织相关用例；复杂场景用 `assert!(...)` / `assert_eq!`

### 4.2 结构
- `setUp`/`tearDown` 等价：`#[test]` 内局部构造 + `tempfile` 等 RAII 清理（Rust 析构自动释放）
- 每个测试只验证一个行为点；用 `group` 注释划分

### 4.3 断言
- 用 `assert!(cond)` / `assert_eq!(a, b)` / `assert!(result.is_ok())`
- 覆盖路径：成功 / 错误（`Err`）/ 边界 / **缺测（`None`）**
- 避免模糊断言；明确表达预期

### 4.4 隔离与 mock
- 外部依赖（Windows API / 文件 / 进程）用 `Option` 返回 / 注入桩 / `#[cfg(feature)]` 隔离；不共享可变全局状态
- 一个测试文件只测一个模块；集成测试覆盖核心用户流（清理 / 启动项切换 / 内存释放）

## 5. 运行命令

```bash
cargo test --workspace --locked --exclude sm-ui                 # 后端默认 feature
cargo test --workspace --all-features --locked --exclude sm-ui  # 含 native 真实采集测试（Windows）
cargo test -p sm-ui --locked                                    # Iced UI crate（CI 独立 job）
cargo test -p sm-core no_frontend_drift                         # 不漂移守卫
cargo llvm-cov --workspace --lcov --output-path lcov.info       # 覆盖率（规划中，未入 CI 门禁）
```

## 6. 最佳实践

- **测试隔离**：每个测试独立、无顺序依赖
- **可读性**：测试名清晰表达意图；关键处加中文注释
- **可维护性**：避免重复；用测试辅助函数；与生产代码同步更新
- **性能**：测试快速执行；避免长 `sleep`，用条件等待 / 注入
- **缺测诚实**：指标缺测必须断言返回 `None`，不得伪造 `0` / 占位值（对应代码审查头号反模式）

## 7. CI 中的测试

1. 代码提交触发 `build.yml`：`cargo test --workspace --locked --exclude sm-ui` + `--all-features --locked --exclude sm-ui` native 测试；`sm-ui` 由独立 job 编译 + 单测
2. CI 全绿后才可合并
3. 覆盖率报告作为质量健康度指标（路线图 M2/M3 强化门禁）

## 8. 版本历史

| 版本 | 更新日期 | 更新内容 | 作者 |
|------|----------|----------|------|
| 1.8.202 | 2026-11-04 | 由 Flutter/Dart 测试规范重写为纯 Rust（cargo test / #[cfg(test)] / tests/ / 覆盖率 / 不漂移守卫） | Sut |
| 1.8.189 | 2026-10-21 | 旧版：Flutter 测试规范（已作废） | Sut |
