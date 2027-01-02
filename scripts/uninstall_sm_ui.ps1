<#
.SYNOPSIS
  SysMaster-Pro 卸载脚本（与 install_sm_ui.ps1 成对，安装时被复制进安装目录）。

.DESCRIPTION
  删除 exe / 清单 / 开始菜单快捷方式 / 卸载注册项，**幂等**：缺项不报错，重复执行仍成功。
  默认保留用户数据（%LOCALAPPDATA%\SysMaster-Pro\*.json 等），`-PurgeUserData` 才一并删除。
  正在运行的实例不被强杀，而是如实报错退出。

  两种作用域与安装脚本一一对应：默认用户级（HKCU + 用户目录），`-Machine` 系统级
  （HKLM + Program Files + 公共开始菜单，**需管理员**，否则 fail-closed exit 3 且不删任何东西）。

.PARAMETER InstallRoot
  安装目录；用户级默认 `%LOCALAPPDATA%\SysMaster-Pro\bin`，`-Machine` 默认
  `%ProgramFiles%\SysMaster-Pro`。

.PARAMETER Machine
  卸载系统级安装（需管理员）。

.PARAMETER PurgeUserData
  连用户数据目录一并删除（默认 %LOCALAPPDATA%\SysMaster-Pro）。

.PARAMETER UserDataRoot
  用户数据目录（默认 %LOCALAPPDATA%\SysMaster-Pro）；仅供测试指向沙箱。
  故意**不**用「安装目录的父目录」推断：系统级安装时父目录是 Program Files，
  自定义 InstallRoot 时更可能误删无关目录。

.PARAMETER Quiet
  少输出（供 QuietUninstallString / 自动化使用）。
#>
param(
    [string]$InstallRoot,
    [switch]$Machine,
    [switch]$PurgeUserData,
    [string]$UserDataRoot,
    [switch]$Quiet
)

$ErrorActionPreference = 'Stop'

function Say([string]$msg) {
    if (-not $Quiet) { Write-Output $msg }
}

if ($Machine) {
    $scope = 'machine'
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
    ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        [Console]::Error.WriteLine('拒绝卸载：-Machine 需要管理员权限（当前进程未提权）。未删除任何文件或注册表，请以管理员身份重跑。')
        exit 3
    }
    if (-not $InstallRoot) { $InstallRoot = Join-Path $env:ProgramFiles 'SysMaster-Pro' }
    $UNINSTALL_KEY = 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\SysMaster-Pro'
    $SHORTCUT = Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\SysMaster-Pro.lnk'
}
else {
    $scope = 'user'
    if (-not $InstallRoot) { $InstallRoot = Join-Path $env:LOCALAPPDATA 'SysMaster-Pro\bin' }
    $UNINSTALL_KEY = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\SysMaster-Pro'
    $SHORTCUT = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\SysMaster-Pro.lnk'
}

$InstallRoot = [System.IO.Path]::GetFullPath($InstallRoot)
$target = Join-Path $InstallRoot 'sm-ui.exe'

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
    $userData = if ($UserDataRoot) { [System.IO.Path]::GetFullPath($UserDataRoot) }
    else { Join-Path $env:LOCALAPPDATA 'SysMaster-Pro' }
    if ((Test-Path -LiteralPath $userData) -and
        (Split-Path -Leaf $userData) -eq 'SysMaster-Pro') {
        Remove-Item -LiteralPath $userData -Recurse -Force
        Say "已删除用户数据：$userData"
    }
}

Say "UNINSTALL[$scope]: 完成"
