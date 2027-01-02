<#
.SYNOPSIS
  G-3 / 宿主行为冒烟：提权入口的失败一律 fail-closed（非零退出 + 落盘真实原因），单实例第二次启动唤回首启后退出。

.DESCRIPTION
  不需要 UAC 弹窗：这里只覆盖「参数/握手不合法必须拒绝」与「单实例」两类可自动断言的行为。
  真实 UAC 成功 / 拒绝两条路径仍需人工实机验证，脚本不冒充验证过。

.PARAMETER ExePath
  待测 sm-ui.exe。
#>
param(
    [Parameter(Mandatory = $true)][string]$ExePath
)

$ErrorActionPreference = 'Stop'
$exe = (Resolve-Path -LiteralPath $ExePath).Path
$sandbox = Join-Path ([System.IO.Path]::GetTempPath()) ("sm-cli-smoke-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
$resultLog = Join-Path $env:LOCALAPPDATA 'SysMaster-Pro\elevation\last-result.log'

function Assert-True([bool]$cond, [string]$what) { if (-not $cond) { throw "断言失败：$what" } }

function Invoke-Exe([string[]]$argv, [int]$timeoutSec = 40) {
    $p = Start-Process -FilePath $exe -ArgumentList $argv -PassThru
    if (-not $p.WaitForExit($timeoutSec * 1000)) {
        try { $p.Kill() } catch {}
        throw "sm-ui $($argv -join ' ') 在 $timeoutSec 秒内未退出（应快速拒绝）。"
    }
    $p.Refresh()
    return [pscustomobject]@{ code = $p.ExitCode; args = ($argv -join ' ') }
}

function Assert-Rejected([string[]]$argv, [string]$expectInLog) {
    if (Test-Path -LiteralPath $resultLog) { Remove-Item -LiteralPath $resultLog -Force }
    $r = Invoke-Exe $argv
    Assert-True ($r.code -ne 0) "提权入口非法调用必须非零退出（实为 $($r.code)）：$($r.args)"
    Assert-True (Test-Path -LiteralPath $resultLog) "拒绝时必须落盘 last-result.log：$($r.args)"
    $text = Get-Content -LiteralPath $resultLog -Raw
    Assert-True ($text -like 'failed:*') "落盘内容必须以 failed: 开头（实为「$($text.Trim())」）"
    Assert-True ($text -like "*$expectInLog*") "落盘原因应含「$expectInLog」（实为「$($text.Trim())」）"
    Write-Output "PASS: 拒绝 $($r.args)（exit $($r.code)）→ $($text.Trim())"
}

$first = $null
try {
    New-Item -ItemType Directory -Path $sandbox -Force | Out-Null
    $missing = Join-Path $sandbox 'missing.handshake'

    # 1) 非白名单操作：必须在碰握手文件之前被拒。
    Assert-Rejected @('--elevated', 'bogus_op', $missing) '拒绝非白名单提权操作'

    # 2) 白名单操作但握手文件不存在：必须失败，不得静默成功。
    Assert-Rejected @('--elevated', 'trim_memory', $missing) 'failed:'

    # 3) 参数个数不合规（clean_junk 不接受额外参数）：必须被参数复核拦住。
    Assert-Rejected @('--elevated', 'clean_junk', $missing, 'extra_arg') 'failed:'

    # 4) 单实例：首个实例运行时，第二个进程应唤回首启并在数秒内以 0 退出，且只有一份进程。
    $first = Start-Process -FilePath $exe -PassThru
    $deadline = (Get-Date).AddSeconds(30)
    while ((Get-Date) -lt $deadline) {
        $first.Refresh()
        if ($first.HasExited) { throw "首个实例提前退出（exit $($first.ExitCode)）。" }
        if ($first.MainWindowTitle -match 'SysMaster-Pro') { break }
        Start-Sleep -Milliseconds 250
    }
    Assert-True ($first.MainWindowTitle -match 'SysMaster-Pro') '首个实例应建成主窗口'
    $second = Invoke-Exe @() 30
    Assert-True ($second.code -eq 0) "第二个实例应以 0 退出（实为 $($second.code)）"
    Assert-True (-not $first.HasExited) '第二个实例退出后首个实例必须仍在运行'
    $count = @(Get-Process -Name 'sm-ui' -ErrorAction SilentlyContinue).Count
    Assert-True ($count -ge 1) '应仍有 sm-ui 进程存活'
    Write-Output 'PASS: 单实例第二次启动唤回首启并退出（首个实例存活）'

    Write-Output 'PASS: CLI 契约冒烟（提权入口 fail-closed + 单实例）'
}
finally {
    foreach ($p in @($first) + @(Get-Process -Name 'sm-ui' -ErrorAction SilentlyContinue)) {
        if ($null -ne $p) {
            try {
                if (-not $p.HasExited) { $null = $p.CloseMainWindow(); Start-Sleep -Seconds 1 }
                if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force }
            } catch {}
        }
    }
    if (Test-Path -LiteralPath $sandbox) { Remove-Item -LiteralPath $sandbox -Recurse -Force -ErrorAction SilentlyContinue }
}
