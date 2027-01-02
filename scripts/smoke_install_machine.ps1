<#
.SYNOPSIS
  G-7 系统级安装冒烟：`-Machine` 在非管理员下必须 fail-closed，在管理员下必须真的装/卸干净。

.DESCRIPTION
  CI runner 的提权状态不受我们控制（有的 runner 默认已提权，有的没有），所以这里**按实测状态
  分支断言**，并把走的是哪条路径如实打印出来——绝不「因为这次是管理员就假装非管理员路径也验过」。

  - 未提权（预期最常见的 CI 形态）：安装 / 卸载 `-Machine` 都必须 exit 3 且 stderr 说明原因，
    并且 **Program Files 与 HKLM 卸载项不得有任何残留**（fail-closed 不能变成半装）。
  - 已提权：完整装 → 校验 HKLM 卸载项 / 清单 scope=machine → 卸 → 幂等复卸，全部干净。

.PARAMETER ExePath
  待安装的 sm-ui.exe。
#>
param(
    [Parameter(Mandatory = $true)][string]$ExePath
)

$ErrorActionPreference = 'Stop'
$exe = (Resolve-Path -LiteralPath $ExePath).Path
$installScript = Join-Path $PSScriptRoot 'install_sm_ui.ps1'
$uninstallScript = Join-Path $PSScriptRoot 'uninstall_sm_ui.ps1'
$machineKey = 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\SysMaster-Pro'
$machineRoot = Join-Path $env:ProgramFiles 'SysMaster-Pro'

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

function Invoke-Ps([string]$script, [string[]]$scriptArgs) {
    $out = & pwsh -NoProfile -ExecutionPolicy Bypass -File $script @scriptArgs 2>&1
    return [pscustomobject]@{ code = $LASTEXITCODE; text = ($out | Out-String) }
}

function Assert-True([bool]$cond, [string]$what) { if (-not $cond) { throw "断言失败：$what" } }

if (-not $isAdmin) {
    $r = Invoke-Ps $installScript @('-ExePath', $exe, '-Machine')
    Assert-True ($r.code -eq 3) "非管理员 install -Machine 应 exit 3，实际 $($r.code)：$($r.text.Trim())"
    Assert-True ($r.text -match '拒绝安装') "非管理员 install -Machine 未说明原因：$($r.text.Trim())"
    Assert-True (-not (Test-Path -LiteralPath $machineRoot)) "fail-closed 失败：$machineRoot 被创建了"
    Assert-True (-not (Test-Path -LiteralPath $machineKey)) "fail-closed 失败：HKLM 卸载项被写入"

    $u = Invoke-Ps $uninstallScript @('-Machine')
    Assert-True ($u.code -eq 3) "非管理员 uninstall -Machine 应 exit 3，实际 $($u.code)：$($u.text.Trim())"
    Assert-True ($u.text -match '拒绝卸载') "非管理员 uninstall -Machine 未说明原因：$($u.text.Trim())"
    Write-Output 'PASS: 系统级安装 fail-closed（未提权：install/uninstall -Machine 均 exit 3，且无任何残留）'
    exit 0
}

# 已提权：真实装 / 卸，并核验注册项与清单作用域。
Remove-Item -LiteralPath $machineRoot -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item -LiteralPath $machineKey -Recurse -Force -ErrorAction SilentlyContinue
try {
    $r = Invoke-Ps $installScript @('-ExePath', $exe, '-Machine')
    Assert-True ($r.code -eq 0) "install -Machine 失败（exit $($r.code)）：$($r.text.Trim())"
    Assert-True ($r.text -match 'INSTALL\[machine\]') "install -Machine 输出未标明作用域：$($r.text.Trim())"
    Assert-True (Test-Path -LiteralPath (Join-Path $machineRoot 'sm-ui.exe')) '未落到 Program Files'
    Assert-True (Test-Path -LiteralPath $machineKey) '未写入 HKLM 卸载项'
    $manifest = Get-Content -LiteralPath (Join-Path $machineRoot 'install.json') -Raw | ConvertFrom-Json
    Assert-True ($manifest.scope -eq 'machine') "清单 scope 不是 machine：$($manifest.scope)"
    $uninstallString = (Get-ItemProperty -Path $machineKey).UninstallString
    Assert-True ($uninstallString -match '-Machine') "卸载项 UninstallString 缺 -Machine：$uninstallString"

    $u = Invoke-Ps $uninstallScript @('-Machine')
    Assert-True ($u.code -eq 0) "uninstall -Machine 失败（exit $($u.code)）：$($u.text.Trim())"
    Assert-True (-not (Test-Path -LiteralPath $machineRoot)) '卸载后 Program Files 目录仍在'
    Assert-True (-not (Test-Path -LiteralPath $machineKey)) '卸载后 HKLM 卸载项仍在'

    $again = Invoke-Ps $uninstallScript @('-Machine')
    Assert-True ($again.code -eq 0) "幂等复卸应成功，实际 $($again.code)：$($again.text.Trim())"
    Write-Output 'PASS: 系统级安装全链路（install -Machine → HKLM 卸载项 + scope=machine → uninstall → 幂等复卸）'
}
finally {
    Remove-Item -LiteralPath $machineRoot -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $machineKey -Recurse -Force -ErrorAction SilentlyContinue
}
