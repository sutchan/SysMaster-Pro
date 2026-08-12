# scripts/build_app.ps1
# 使用本机已安装 Flutter 构建 Windows Release 应用
# 用法（PowerShell）：
#   powershell -ExecutionPolicy Bypass -File scripts/build_app.ps1

$ErrorActionPreference = 'Stop'

# 以脚本所在目录定位仓库根（scripts/ 的上级目录），避免硬编码路径
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$repo = Split-Path -Parent $scriptDir
Set-Location $repo

# 优先使用本机已安装 Flutter（避免重新 clone）
$flutterCandidates = @(
    'E:\Program Files\Flutter\bin',
    'C:\src\flutter\bin',
    "$env:LOCALAPPDATA\flutter\bin"
)
$flutterBin = $null
foreach ($c in $flutterCandidates) {
    if ([string]::IsNullOrEmpty($c)) { continue }
    $bat = Join-Path $c 'flutter.bat'
    if (Test-Path $bat) { $flutterBin = $c; break }
}
# 回退到 PATH 中的 flutter
if (-not $flutterBin) {
    $flutterInPath = Get-Command flutter.bat -ErrorAction SilentlyContinue
    if ($flutterInPath) { $flutterBin = Split-Path -Parent $flutterInPath.Source }
}
if (-not $flutterBin) {
    Write-Host '[ERROR] 未找到 Flutter SDK，请先安装或运行 scripts/setup_flutter.ps1' -ForegroundColor Red
    exit 1
}
$env:Path = "$flutterBin;$env:Path"
Write-Host "使用 Flutter: $flutterBin" -ForegroundColor Cyan

Write-Host '=== pub get ===' -ForegroundColor Yellow
& flutter.bat pub get
if ($LASTEXITCODE -ne 0) { Write-Host '[ERROR] pub get 失败' -ForegroundColor Red; exit 1 }

Write-Host '=== build windows --release ===' -ForegroundColor Yellow
& flutter.bat build windows --release
if ($LASTEXITCODE -ne 0) { Write-Host '[ERROR] 构建失败' -ForegroundColor Red; exit 1 }

Write-Host '=== 构建成功 ===' -ForegroundColor Green
Write-Host "产物: $repo\build\windows\x64\runner\Release\sysmaster_pro.exe" -ForegroundColor Cyan
