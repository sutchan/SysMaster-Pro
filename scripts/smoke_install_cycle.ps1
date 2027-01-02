<#
.SYNOPSIS
  G-7 安装生命周期冒烟：安装 → 校验 → 升级 → 回滚 → 卸载 → 幂等复卸。

.DESCRIPTION
  只在用户级（HKCU + 用户目录）动作，不需要管理员。安装目录默认在 %TEMP% 下，
  用户数据默认用临时目录模拟，避免污染运行机上的真实配置。
  任一断言失败即 fail，不留「看起来成功」的中间态。

.PARAMETER ExePath
  待测 sm-ui.exe（CI 里是 target/release/sm-ui.exe）。
#>
param(
    [Parameter(Mandatory = $true)][string]$ExePath
)

$ErrorActionPreference = 'Stop'
$source = (Resolve-Path -LiteralPath $ExePath).Path
$sandbox = Join-Path ([System.IO.Path]::GetTempPath()) ("sm-install-smoke-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
$installRoot = Join-Path $sandbox 'SysMaster-Pro\bin'
$userData = Join-Path $sandbox 'SysMaster-Pro'
$UNINSTALL_KEY = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\SysMaster-Pro'
$SHORTCUT = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\SysMaster-Pro.lnk'
$installScript = Join-Path $PSScriptRoot 'install_sm_ui.ps1'
$uninstallScript = Join-Path $PSScriptRoot 'uninstall_sm_ui.ps1'

function Get-Sha256([string]$path) { (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() }
function Assert-True([bool]$cond, [string]$what) { if (-not $cond) { throw "断言失败：$what" } }
function Assert-Gone([string]$path, [string]$what) { Assert-True (-not (Test-Path -LiteralPath $path)) "应已删除：$what ($path)" }

$sourceHash = Get-Sha256 $source
$exeVersion = (Get-Item -LiteralPath $source).VersionInfo.ProductVersion
Assert-True (-not [string]::IsNullOrWhiteSpace($exeVersion)) '被测 exe 必须带版本资源'
$installedExe = Join-Path $installRoot 'sm-ui.exe'
$prevExe = Join-Path $installRoot 'sm-ui.exe.prev'
$manifestPath = Join-Path $installRoot 'install.json'

try {
    New-Item -ItemType Directory -Path $userData -Force | Out-Null
    Set-Content -LiteralPath (Join-Path $userData 'settings.json') -Value '{"theme":"dark"}' -Encoding utf8

    # 1) 全新安装
    & $installScript -ExePath $source -InstallRoot $installRoot | Write-Output
    Assert-True (Test-Path -LiteralPath $installedExe) '安装后 exe 应存在'
    Assert-True ((Get-Sha256 $installedExe) -eq $sourceHash) '安装后的 exe 应与源文件字节一致'
    $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    Assert-True ($manifest.action -eq 'install') "首次安装 action 应为 install，实为 $($manifest.action)"
    Assert-True ($manifest.version -eq $exeVersion) "清单版本应为 $exeVersion，实为 $($manifest.version)"
    Assert-True (Test-Path -LiteralPath $SHORTCUT) '应创建开始菜单快捷方式'
    Assert-True (Test-Path -LiteralPath $UNINSTALL_KEY) '应写入 HKCU 卸载项'
    $entry = Get-ItemProperty -LiteralPath $UNINSTALL_KEY
    Assert-True ($entry.DisplayName -eq 'SysMaster-Pro') '卸载项 DisplayName 不正确'
    Assert-True ($entry.DisplayVersion -eq $manifest.version) '卸载项 DisplayVersion 应与清单版本一致'
    Assert-True ($entry.EstimatedSize -gt 0) '卸载项 EstimatedSize 应大于 0'
    Assert-True ($entry.UninstallString -like "*uninstall.ps1*") 'UninstallString 应指向自带卸载脚本'

    # 2) 升级：换一个内容不同的构建（版本资源不变、字节不同）⇒ 旧文件应备份为 .prev
    $fakeDir = Join-Path $sandbox 'upgrade'
    New-Item -ItemType Directory -Path $fakeDir -Force | Out-Null
    $fakeExe = Join-Path $fakeDir 'sm-ui.exe'
    $bytes = [System.IO.File]::ReadAllBytes($source)
    [System.IO.File]::WriteAllBytes($fakeExe, [byte[]]($bytes + [byte[]]::new(512)))
    & $installScript -ExePath $fakeExe -InstallRoot $installRoot | Write-Output
    Assert-True (Test-Path -LiteralPath $prevExe) '升级后应保留上一版本备份 sm-ui.exe.prev'
    Assert-True ((Get-Sha256 $prevExe) -eq $sourceHash) '备份内容应为原安装版本'
    $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    Assert-True ($manifest.action -eq 'upgrade') "升级 action 应为 upgrade，实为 $($manifest.action)"
    Assert-True ($manifest.previousVersion -eq $exeVersion) "升级应记录上一版本 $exeVersion"
    Assert-True ((Get-Sha256 $installedExe) -ne $sourceHash) '升级后 exe 应已替换为新构建'

    # 3) 回滚：一次回滚必须回到原构建
    & $installScript -ExePath $fakeExe -InstallRoot $installRoot -Rollback | Write-Output
    Assert-True ((Get-Sha256 $installedExe) -eq $sourceHash) '回滚后 exe 应恢复为原构建'
    Assert-True (-not (Test-Path -LiteralPath $prevExe)) '回滚后备份应被消费'
    $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    Assert-True ($manifest.action -eq 'rollback') "回滚 action 应为 rollback，实为 $($manifest.action)"

    # 4) 卸载：文件 / 快捷方式 / 卸载项清空，但默认保留用户数据
    & $uninstallScript -InstallRoot $installRoot -Quiet | Write-Output
    Assert-Gone $installedExe '主程序 exe'
    Assert-Gone $prevExe '上一版本备份'
    Assert-Gone $manifestPath '安装清单'
    Assert-Gone $SHORTCUT '开始菜单快捷方式'
    Assert-Gone $UNINSTALL_KEY 'HKCU 卸载项'
    Assert-Gone $installRoot '已清空的安装目录'
    Assert-True (Test-Path -LiteralPath (Join-Path $userData 'settings.json')) '默认卸载应保留用户数据'

    # 5) 幂等：重复卸载仍成功，不因缺项失败
    & $uninstallScript -InstallRoot $installRoot -Quiet | Write-Output

    # 6) -PurgeUserData：连用户数据一并删除
    & $installScript -ExePath $source -InstallRoot $installRoot | Write-Output
    & $uninstallScript -InstallRoot $installRoot -UserDataRoot $userData -PurgeUserData -Quiet | Write-Output
    Assert-Gone $userData '用户数据目录（-PurgeUserData）'

    Write-Output "PASS: install lifecycle smoke (install/upgrade/rollback/uninstall/purge), version $($manifest.version)."
}
finally {
    if (Test-Path -LiteralPath $UNINSTALL_KEY) { Remove-Item -LiteralPath $UNINSTALL_KEY -Recurse -Force -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath $SHORTCUT) { Remove-Item -LiteralPath $SHORTCUT -Force -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath $sandbox) { Remove-Item -LiteralPath $sandbox -Recurse -Force -ErrorAction SilentlyContinue }
}
