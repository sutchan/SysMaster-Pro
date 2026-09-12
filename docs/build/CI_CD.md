# CI/CD 与发布分发

**文档版本**: 1.8.118
**更新日期**: 2026-09-12
**作者**: Sut
**对应应用版本**: 1.8.118

## 1. 流水线概览

CI 由 `.github/workflows/build.yml`（名称 `Windows Build`）驱动，触发条件：
- `push` 到 `main` / `develop`
- `pull_request` 到 `main`

运行环境：`windows-latest`（GitHub-hosted Runner）。同分支并发运行通过 `concurrency` 自动取消过期 run，单 job 超时 30 分钟。

## 2. 阶段说明

| 阶段 | 命令 | 失败含义 |
|------|------|----------|
| 检出 | `actions/checkout@v6` | — |
| Flutter 环境 | `subosito/flutter-action@v2`（cache: true 缓存 pub 依赖），版本 `3.38.5`（stable） | SDK 版本不匹配 |
| 依赖安装 | `flutter pub get` | pubspec 依赖解析失败 |
| 生成本地化 | `flutter gen-l10n` | `.arb` 占位符/语法错误 |
| 一致性校验 | `git status --porcelain lib/l10n` 非空即失败 | 提交版 `lib/l10n/*.dart` 与 `.arb` 脱节（开发者改 `.arb` 未重跑 `flutter gen-l10n`），提示本地重新生成后再提交 |
| 静态分析 | `flutter analyze` | 存在 lint/类型错误（含 `always_specify_types` 等规则） |
| 测试 | `flutter test` | 单元/Widget 测试未通过（注意：涉及 Windows COM 的回收站软删除测试需避免真实执行） |
| 构建 | `flutter build windows --release` | 发布构建失败 |
| 产物上传 | `actions/upload-artifact@v7`，名称 `SysMaster-Pro-{版本}-windows-x64`（版本动态取自 `pubspec.yaml`），路径 `build/windows/x64/runner/Release` | 产物缺失则 `if-no-files-found: error` |

## 3. 产物与签名

- CI 产出未签名的 `Release` 目录压缩包（artifact），**不自动发布到商店**。
- 发布到分发渠道前，应在本地/发布流水线对可执行文件进行 **代码签名**（见安全报告 R-09：签名公钥固化、防降级）。

## 4. 自动更新通道（规划中，R-09）

目标形态：应用内检测 `VERSION` 增量更新，下载包强制签名校验 + 版本单调递增。
当前状态：🟢 规划中，规范见 `docs/ROADMAP.md`。

## 5. 本地等价命令

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter build windows --release
```

## 6. 相关文档

- [项目架构规范](../项目架构规范.md) §构建与发布规范
- [测试指南](../testing/README.md)
- [安全审查报告](../technical/security_best_practices_report.md)（SEC / R-09）
- [发展路线图](../ROADMAP.md)
