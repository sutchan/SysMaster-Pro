<#
.SYNOPSIS
  SysMaster-Pro 用户级卸载脚本（与 install_sm_ui.ps1 成对，安装时被复制进安装目录）。

.DESCRIPTION
  删除 exe / 清单 / 开始菜单快捷方式 / HKCU 卸载项，**幂等**：
  缺项不报错，重复执行仍成功。默认保留用户数据（%LOCALAPPDATA%\SysMaster-Pro\*.json 等），
  `-PurgeUserData` 才连同用户数据一并删除。正在运行的实例不被强杀，而是如实报错退出。

.PARAMETER InstallRoot
  安装目录，默认 %LOCALAPPDATA%\SysMaster-Pro\bin。

.PARAMETER PurgeUserData
  连用户数据目录（%LOCALAPPDATA%\SysMaster-Pro）一并删除。

.PARAMETER Quiet
  少输出（供 QuietUninstallString / 自动化使用）。
#>
param(
    [string]$InstallRoot = (Join-Path $env:LOCALAPPDATA 'SysMaster-Pro\bin'),
    [switch]$PurgeUserData,
    [switch]$Quiet
)

$ErrorActionPreference = 'Stop'

$UNINSTALL_KEY = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\SysMaster-Pro'
$SHORTCUT = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\SysMaster-Pro.lnk'
$InstallRoot = [System.IO.Path]::GetFullPath($InstallRoot)
$target = Join-Path $InstallRoot 'sm-ui.exe'

function Say([string]$msg) {
    if (-not $Quiet) { Write-Output $msg }
}

# 正在运行的实例：从安装目录启动的进程必须先退出，否则 exe 被占用（不静默强杀）。
$running = @(Get-Process -Name 'sm-ui' -ErrorAction SilentlyContinue | Where-Object {
        try { $_.Path -eq $target } catch { $false }
    })
if ($running.Count -gt 0) {
    throw "卸载中止：$($running.Count) 个 sm-ui 实例仍在运行（PID $((($running | ForEach-Object Id) -join ', '))），请先退出应用。"
}

if (Test-Path -LiteralPath $UNINSTALL_KEY) {
    Remove-Item -LiteralPath $UNINSTALL_KEY -Recurse -Force
    Say "已移除卸载项：$UNINSTALL_KEY"
}

if (Test-Path -LiteralPath $SHORTCUT) {
    Remove-Item -LiteralPath $SHORTCUT -Force
    Say "已移除快捷方式：$SHORTCUT"
}

foreach ($f in @('sm-ui.exe', 'sm-ui.exe.prev', 'install.json', 'uninstall.ps1')) {
    $p = Join-Path $InstallRoot $f
    if (Test-Path -LiteralPath $p) {
        Remove-Item -LiteralPath $p -Force
        Say "已删除：$p"
    }
}

if ((Test-Path -LiteralPath $InstallRoot) -and
    -not (Get-ChildItem -LiteralPath $InstallRoot -Force | Select-Object -First 1)) {
    Remove-Item -LiteralPath $InstallRoot -Force
    Say "已删除空目录：$InstallRoot"
}

if ($PurgeUserData) {
    $userData = Split-Path -Parent $InstallRoot
    if ((Test-Path -LiteralPath $userData) -and
        (Split-Path -Leaf $userData) -eq 'SysMaster-Pro') {
        Remove-Item -LiteralPath $userData -Recurse -Force
        Say "已删除用户数据：$userData"
    }
}

Say 'UNINSTALL: 完成'
