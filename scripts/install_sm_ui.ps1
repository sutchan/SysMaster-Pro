<#
.SYNOPSIS
  SysMaster-Pro 用户级安装脚本（G-7 第一步：可安装 / 可卸载 / 可回滚）。

.DESCRIPTION
  只写 HKCU 与用户目录，不需要管理员，不写系统服务、不改系统 PATH。
  安装结果：
    <InstallRoot>\sm-ui.exe        主线二进制
    <InstallRoot>\install.json    版本 / SHA256 / 安装时间清单
    <InstallRoot>\uninstall.ps1   自带的卸载脚本（卸载注册项直接引用它）
    开始菜单快捷方式 SysMaster-Pro.lnk
    HKCU\...\Uninstall\SysMaster-Pro 卸载项（含 DisplayVersion / DisplayIcon）

  升级时若目标 exe 内容不同，先把旧文件保留为 sm-ui.exe.prev；
  `-Rollback` 用该备份回滚一次（回滚后备份被消费）。

.PARAMETER ExePath
  待安装的 sm-ui.exe 路径。

.PARAMETER InstallRoot
  安装目录，默认 %LOCALAPPDATA%\SysMaster-Pro\bin。

.PARAMETER Rollback
  回滚到 sm-ui.exe.prev（无备份时报错，不静默成功）。

.PARAMETER NoShortcut
  不创建开始菜单快捷方式（用于自动化 / 服务场景）。
#>
param(
    [Parameter(Mandatory = $true)][string]$ExePath,
    [string]$InstallRoot = (Join-Path $env:LOCALAPPDATA 'SysMaster-Pro\bin'),
    [switch]$Rollback,
    [switch]$NoShortcut
)

$ErrorActionPreference = 'Stop'

$UNINSTALL_KEY = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\SysMaster-Pro'
$APPDATA_PROGRAMS = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
$SHORTCUT = Join-Path $APPDATA_PROGRAMS 'SysMaster-Pro.lnk'

$source = (Resolve-Path -LiteralPath $ExePath).Path
$InstallRoot = [System.IO.Path]::GetFullPath($InstallRoot)
$target = Join-Path $InstallRoot 'sm-ui.exe'
$prev = Join-Path $InstallRoot 'sm-ui.exe.prev'
$manifestPath = Join-Path $InstallRoot 'install.json'
$uninstallCopy = Join-Path $InstallRoot 'uninstall.ps1'

function Get-Sha256([string]$path) {
    (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()
}

function Get-ExeVersion([string]$path) {
    $v = (Get-Item -LiteralPath $path).VersionInfo
    if ([string]::IsNullOrWhiteSpace($v.ProductVersion)) { $v.FileVersion } else { $v.ProductVersion }
}

function Write-Shortcut([string]$linkPath, [string]$targetPath, [string]$workDir) {
    $shell = New-Object -ComObject WScript.Shell
    $link = $shell.CreateShortcut($linkPath)
    $link.TargetPath = $targetPath
    $link.WorkingDirectory = $workDir
    $link.IconLocation = "$targetPath,0"
    $link.Description = 'SysMaster-Pro 系统优化工具'
    $link.Save()
}

function Write-UninstallEntry([string]$version, [int]$sizeKb) {
    New-Item -Path $UNINSTALL_KEY -Force | Out-Null
    $quotedRoot = '"' + $InstallRoot + '"'
    Set-ItemProperty -Path $UNINSTALL_KEY -Name 'DisplayName' -Value 'SysMaster-Pro'
    Set-ItemProperty -Path $UNINSTALL_KEY -Name 'DisplayVersion' -Value $version
    Set-ItemProperty -Path $UNINSTALL_KEY -Name 'Publisher' -Value 'Sut'
    Set-ItemProperty -Path $UNINSTALL_KEY -Name 'InstallLocation' -Value $InstallRoot
    Set-ItemProperty -Path $UNINSTALL_KEY -Name 'DisplayIcon' -Value "$target,0"
    Set-ItemProperty -Path $UNINSTALL_KEY -Name 'UninstallString' -Value (
        "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$uninstallCopy`" -InstallRoot $quotedRoot")
    Set-ItemProperty -Path $UNINSTALL_KEY -Name 'QuietUninstallString' -Value (
        "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$uninstallCopy`" -InstallRoot $quotedRoot -Quiet")
    Set-ItemProperty -Path $UNINSTALL_KEY -Name 'NoModify' -Value 1 -Type DWord
    Set-ItemProperty -Path $UNINSTALL_KEY -Name 'NoRepair' -Value 1 -Type DWord
    Set-ItemProperty -Path $UNINSTALL_KEY -Name 'EstimatedSize' -Value $sizeKb -Type DWord
}

New-Item -ItemType Directory -Path $InstallRoot -Force | Out-Null

if ($Rollback) {
    if (-not (Test-Path -LiteralPath $prev)) {
        throw "回滚失败：$prev 不存在（没有可回滚的上一版本）。"
    }
    if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Force }
    Move-Item -LiteralPath $prev -Destination $target
    $version = Get-ExeVersion $target
    $sha = Get-Sha256 $target
    $sizeKb = [int]((Get-Item -LiteralPath $target).Length / 1KB)
    [pscustomobject]@{
        action     = 'rollback'
        install    = $InstallRoot
        exe        = $target
        version    = $version
        sha256     = $sha
        installedAt = (Get-Date).ToString('o')
    } | ConvertTo-Json -Compress | Out-File -LiteralPath $manifestPath -Encoding utf8
    if (-not $NoShortcut) { Write-Shortcut $SHORTCUT $target $InstallRoot }
    Write-UninstallEntry $version $sizeKb
    Write-Output "ROLLBACK: $target -> version $version (sha256 $($sha.Substring(0,12)))"
    exit 0
}

$incoming = Get-Sha256 $source
$previousVersion = $null
if (Test-Path -LiteralPath $target) {
    $currentHash = Get-Sha256 $target
    if ($currentHash -ne $incoming) {
        $previousVersion = Get-ExeVersion $target
        Copy-Item -LiteralPath $target -Destination $prev -Force
    }
}

Copy-Item -LiteralPath $source -Destination $target -Force
$version = Get-ExeVersion $target
$sha = Get-Sha256 $target
$sizeKb = [int]((Get-Item -LiteralPath $target).Length / 1KB)

if (-not $NoShortcut) {
    New-Item -ItemType Directory -Path $APPDATA_PROGRAMS -Force | Out-Null
    Write-Shortcut $SHORTCUT $target $InstallRoot
}
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'uninstall_sm_ui.ps1') -Destination $uninstallCopy -Force
Write-UninstallEntry $version $sizeKb

[pscustomobject]@{
    action          = if ($previousVersion) { 'upgrade' } else { 'install' }
    install         = $InstallRoot
    exe             = $target
    version         = $version
    sha256          = $sha
    previousVersion = $previousVersion
    shortcut        = if ($NoShortcut) { $null } else { $SHORTCUT }
    installedAt     = (Get-Date).ToString('o')
} | ConvertTo-Json -Compress | Out-File -LiteralPath $manifestPath -Encoding utf8

Write-Output "INSTALL: $target -> version $version (sha256 $($sha.Substring(0,12)))$(if ($previousVersion) { ", 上一版本 $previousVersion 已备份" })"
