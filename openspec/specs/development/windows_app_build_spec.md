# Windows 应用构建规范
**文档版本**: 1.0.16
**更新日期**: 2025-12-26
**作�?*: Sut
**对应应用版本**: 1.0.15
## 1. 构建概述
本规范旨在为 SysMaster-Pro Windows 应用提供统一的构建标准和流程，确保构建产物的质量、一致性和可靠性�?
## 2. 构建环境要求
### 2.1 操作系统
- Windows 10 �?Windows 11�?4位）
- 至少 8GB RAM
- 至少 50GB 可用磁盘空间
### 2.2 开发工�?
- Flutter SDK 3.0+（Windows 版本�?
- Dart SDK 3.0+（随 Flutter 安装�?
- Visual Studio 2022（包�?Windows 开发工作负载）
- CMake 3.16+（随 Visual Studio 安装�?
- Ninja 构建系统（随 Flutter 安装�?
### 2.3 环境配置
- 设置 Flutter 环境变量
- 安装 Windows 开发证�?
- 配置签名工具
## 3. 构建流程
### 3.1 构建前准�?
- 检�?Flutter 环境：`flutter doctor`
- 确保所有依赖已更新：`flutter pub get`
- 运行代码分析：`flutter analyze`
- 运行测试：`flutter test`
### 3.2 调试构建
- 命令：`flutter run -d windows`
- 用于开发和调试
- 包含调试符号
- 不进行代码优�?
### 3.3 发布构建
- 命令：`flutter build windows --release`
- 用于生产环境
- 移除调试符号
- 进行代码优化
- 生成最终可执行文件
### 3.4 构建产物
- 可执行文件：`build\windows\runner\Release\sysmaster_pro.exe`
- 依赖库：`build\windows\runner\Release\*.dll`
- 资源文件：`build\windows\runner\Release\data\`
- Flutter 资源：`build\windows\runner\Release\data\flutter_assets\`
## 4. 构建配置
### 4.1 pubspec.yaml 配置
- 正确配置应用名称、版本和描述
- 配置 Windows 特定依赖
- 配置资源文件路径
### 4.2 windows\runner\Runner.rc 配置
- 应用图标
- 应用版本信息
- 版权信息
- 公司名称
### 4.3 CMake 配置
- windows\CMakeLists.txt
- windows\runner\CMakeLists.txt
- 配置构建选项
- 配置依赖�?
## 5. 代码签名
### 5.1 签名要求
- 所有发布版本必须进行代码签�?
- 使用有效的代码签名证�?
- 签名算法：SHA256
### 5.2 签名流程
- 生成签名证书（如果没有）
- 配置签名工具
- 构建后自动签�?
- 验证签名有效�?
### 5.3 签名命令
```bash
# 使用 signtool 进行签名
signtool sign /tr http://timestamp.digicert.com /td sha256 /fd sha256 /a build\windows\runner\Release\sysmaster_pro.exe
```
## 6. 安装包制�?
### 6.1 安装包类�?
- MSI 安装包（推荐�?
- EXE 安装�?
- ZIP 压缩�?
### 6.2 安装包工�?
- WiX Toolset（用于制�?MSI 包）
- Inno Setup（用于制�?EXE 包）
- 7-Zip（用于制�?ZIP 包）
### 6.3 安装包配�?
- 应用名称和版�?
- 安装路径
- 桌面快捷方式
- 开始菜单快捷方�?
- 卸载程序
## 7. 构建优化
### 7.1 大小优化
- 移除未使用的资源
- 优化图片资源
- 启用代码压缩
- 移除调试符号
### 7.2 性能优化
- 启用 AOT 编译
- 优化依赖�?
- 减少启动时间
- 优化内存使用
### 7.3 安全性优�?
- 启用安全编译选项
- 配置 ASLR �?DEP
- 移除敏感信息
- 加密配置文件
## 8. 构建自动�?
### 8.1 CI/CD 配置
- GitHub Actions 配置
- 构建触发条件
- 构建矩阵配置
- 构建结果通知
### 8.2 自动化脚�?
- 构建脚本：`build_windows.ps1`
- 测试脚本：`test_windows.ps1`
- 打包脚本：`package_windows.ps1`
- 发布脚本：`publish_windows.ps1`
### 8.3 构建日志
- 保存构建日志
- 分析构建失败原因
- 构建统计信息
## 9. 构建验证
### 9.1 基本验证
- 检查可执行文件是否存在
- 检查依赖库是否完整
- 检查资源文件是否正�?
### 9.2 功能验证
- 启动应用
- 验证基本功能
- 验证性能指标
- 验证稳定�?
### 9.3 兼容性验�?
- 在不�?Windows 版本上测�?
- 在不同硬件配置上测试
- 验证不同分辨率支�?
## 10. 发布流程
### 10.1 版本管理
- 使用语义化版本号：MAJOR.MINOR.PATCH
- 更新 pubspec.yaml 中的版本
- 更新 Runner.rc 中的版本信息
- 更新 CHANGELOG.md
### 10.2 发布准备
- 创建发布分支
- 运行最终测�?
- 生成发布构建
- 制作安装�?
### 10.3 发布渠道
- GitHub Releases
- 官方网站下载
- 第三方应用商�?
- 企业内部发布
### 10.4 发布说明
- 版本更新日志
- 新功能介�?
- 已知问题
- 系统要求
## 11. 常见问题和解决方�?
### 11.1 构建失败
- 检�?Flutter 环境
- 检查依赖版�?
- 检�?Visual Studio 配置
- 查看详细构建日志
### 11.2 签名错误
- 检查证书有效�?
- 检查签名工具配�?
- 检查时间戳服务�?
### 11.3 运行时错�?
- 检查依赖库完整�?
- 检查资源文件路�?
- 检查权限设�?
## 12. 最佳实�?
- 使用 CI/CD 自动化构�?
- 定期更新依赖
- 保持构建环境清洁
- 记录构建流程和结�?
- 定期备份构建配置

