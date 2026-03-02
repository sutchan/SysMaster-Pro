<#
构建 C 盘清理工具独立可执行文件
版本: 1.0.0
日期: 2026-03-02
#>

$outputDir = ".\dist\c_drive_cleaner"

# 检查 Flutter 是否可用
try {
    flutter --version | Out-Null
} catch {
    Write-Host "错误: 未找到 Flutter SDK，请确保 Flutter 已安装并添加到系统 PATH" -ForegroundColor Red
    Read-Host "按 Enter 键退出..."
    exit 1
}

# 创建输出目录
if (-not (Test-Path $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
}

Write-Host "开始构建 C 盘清理工具..."
Write-Host "============================"

# 使用 Flutter 构建 Windows 应用
try {
    flutter build windows --release --target lib\c_drive_cleaner_main.dart
} catch {
    Write-Host "构建失败: $($_.Exception.Message)" -ForegroundColor Red
    Read-Host "按 Enter 键退出..."
    exit 1
}

Write-Host "构建成功！" -ForegroundColor Green

# 复制构建产物到输出目录
$buildDir = "build\windows\runner\Release"
if (Test-Path $buildDir) {
    Copy-Item -Path "$buildDir\*" -Destination $outputDir -Recurse -Force
    Write-Host "构建产物已复制到: $outputDir" -ForegroundColor Green
} else {
    Write-Host "错误: 构建目录不存在" -ForegroundColor Red
    Read-Host "按 Enter 键退出..."
    exit 1
}

Write-Host "============================"
Write-Host "C 盘清理工具构建完成！" -ForegroundColor Green
Read-Host "按 Enter 键退出..."
