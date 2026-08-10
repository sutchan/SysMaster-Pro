# scripts/setup_flutter.ps1 v1.5.2
# 一键安装并配置 Flutter Windows 开发环境（stable 渠道）
# 用法（管理员 PowerShell）：
#   powershell -ExecutionPolicy Bypass -File scripts/setup_flutter.ps1

$ErrorActionPreference = 'Stop'

$FLUTTER_DIR = 'C:\src\flutter'
$FLUTTER_BIN = Join-Path $FLUTTER_DIR 'bin'

Write-Host '=== Flutter 环境安装脚本 ===' -ForegroundColor Cyan

# 1. 准备目录
if (-not (Test-Path 'C:\src')) {
    Write-Host '创建 C:\src 目录' -ForegroundColor Yellow
    New-Item -ItemType Directory -Path 'C:\src' | Out-Null
}

# 2. 克隆 Flutter SDK（若未存在）
if (Test-Path $FLUTTER_DIR) {
    Write-Host 'Flutter 目录已存在，跳过 clone' -ForegroundColor Green
} else {
    Write-Host '克隆 Flutter stable 分支（耗时较长，请耐心等待）...' -ForegroundColor Yellow
    git clone https://github.com/flutter/flutter.git -b stable $FLUTTER_DIR
    if ($LASTEXITCODE -ne 0) { throw 'git clone 失败' }
    Write-Host 'Flutter 克隆完成' -ForegroundColor Green
}

# 3. 临时加入 PATH（当前会话）
$env:Path = "$FLUTTER_BIN;$env:Path"

# 4. 首次运行，下载 Dart SDK 与工具
Write-Host '运行 flutter --version（首次会下载 Dart SDK）...' -ForegroundColor Yellow
flutter --version
if ($LASTEXITCODE -ne 0) { throw 'flutter --version 失败' }

# 5. 启用 Windows 桌面支持
Write-Host '启用 Windows 桌面支持' -ForegroundColor Yellow
flutter config --enable-windows-desktop

# 6. 环境检查
Write-Host '运行 flutter doctor（检查工具链）...' -ForegroundColor Yellow
flutter doctor

# 7. 持久化 PATH 到系统环境变量（需管理员权限）
try {
    $machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    if ($machinePath -notlike "*$FLUTTER_BIN*") {
        [Environment]::SetEnvironmentVariable(
            'Path',
            "$machinePath;$FLUTTER_BIN",
            'Machine'
        )
        Write-Host "已将 $FLUTTER_BIN 写入系统 PATH" -ForegroundColor Green
    } else {
        Write-Host '系统 PATH 已包含 Flutter，无需重复添加' -ForegroundColor Green
    }
} catch {
    Write-Host "写入系统 PATH 失败（可能无管理员权限）：$_" -ForegroundColor Red
    Write-Host "请手动将 $FLUTTER_BIN 加入 PATH" -ForegroundColor Yellow
}

Write-Host '=== 安装脚本结束 ===' -ForegroundColor Cyan
Write-Host '后续构建项目可执行：scripts\build_with_vs2026.bat' -ForegroundColor Cyan
