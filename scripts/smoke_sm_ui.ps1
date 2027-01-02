param(
    [Parameter(Mandatory = $true)]
    [string]$ExePath
)

$ErrorActionPreference = 'Stop'
$exe = (Resolve-Path $ExePath).Path
$root = Split-Path (Split-Path (Split-Path $exe -Parent) -Parent) -Parent
$expected = (Get-Content (Join-Path $root 'VERSION') -Raw).Trim()
$outLog = Join-Path ([System.IO.Path]::GetTempPath()) 'sm-ui.smoke.stdout.log'
$errLog = Join-Path ([System.IO.Path]::GetTempPath()) 'sm-ui.smoke.stderr.log'

function Show-CrashDiagnostics {
    foreach ($f in @($outLog, $errLog)) {
        if (Test-Path -LiteralPath $f) {
            Write-Output "--- $f ---"
            Get-Content -LiteralPath $f -Tail 40 | ForEach-Object { Write-Output $_ }
        }
    }
    $base = Join-Path $env:LOCALAPPDATA 'SysMaster-Pro'
    if (Test-Path -LiteralPath $base) {
        Get-ChildItem -LiteralPath $base -Recurse -File -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending |
            Select-Object -First 5 |
            ForEach-Object {
                Write-Output "--- $($_.FullName) ---"
                Get-Content -LiteralPath $_.FullName -Tail 20 | ForEach-Object { Write-Output $_ }
            }
    }
}

function Invoke-ScreenNavigationSmoke {
    param($Proc)
    if (-not ('Smoke.Native' -as [type])) {
        Add-Type -Namespace Smoke -Name Native -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("user32.dll", SetLastError = true)]
public static extern bool PostMessage(System.IntPtr hWnd, uint msg, System.IntPtr wParam, System.IntPtr lParam);
[System.Runtime.InteropServices.DllImport("user32.dll", SetLastError = true)]
public static extern System.IntPtr SendMessageTimeout(System.IntPtr hWnd, uint msg, System.IntPtr wParam, System.IntPtr lParam, uint flags, uint timeout, out System.IntPtr result);
'@
    }
    $Proc.Refresh()
    $hwnd = $Proc.MainWindowHandle
    if ($hwnd -eq [IntPtr]::Zero) { throw 'sm-ui main window handle unavailable for navigation smoke.' }
    $WM_KEYDOWN = 0x0100
    $WM_KEYUP = 0x0101
    $VK_CONTROL = 0x11
    $VK_TAB = 0x09
    # 简单版 6 屏 / 专家版 10 屏：12 次 Ctrl+Tab 覆盖两种模式的全部屏位并回绕一轮。
    $steps = 12
    [void][Smoke.Native]::PostMessage($hwnd, $WM_KEYDOWN, [IntPtr]$VK_CONTROL, [IntPtr]::Zero)
    try {
        for ($i = 0; $i -lt $steps; $i++) {
            [void][Smoke.Native]::PostMessage($hwnd, $WM_KEYDOWN, [IntPtr]$VK_TAB, [IntPtr]::Zero)
            [void][Smoke.Native]::PostMessage($hwnd, $WM_KEYUP, [IntPtr]$VK_TAB, [IntPtr]::Zero)
            Start-Sleep -Milliseconds 200
            $Proc.Refresh()
            if ($Proc.HasExited) {
                Show-CrashDiagnostics
                throw "sm-ui crashed during screen navigation (step $($i + 1)/$steps, exit $($Proc.ExitCode))."
            }
        }
    }
    finally {
        [void][Smoke.Native]::PostMessage($hwnd, $WM_KEYUP, [IntPtr]$VK_CONTROL, [IntPtr]::Zero)
    }
    $result = [IntPtr]::Zero
    $ok = [Smoke.Native]::SendMessageTimeout($hwnd, 0, [IntPtr]::Zero, [IntPtr]::Zero, 0x0002, 5000, [ref]$result)
    if ($ok -eq [IntPtr]::Zero) { throw 'sm-ui window stopped responding after screen navigation.' }
    Write-Output "PASS: screen navigation smoke ($steps x Ctrl+Tab), window responsive."
}

$proc = $null
try {
    $proc = Start-Process -FilePath $exe -PassThru -RedirectStandardOutput $outLog -RedirectStandardError $errLog
    $deadline = (Get-Date).AddSeconds(25)
    $title = ''
    while ((Get-Date) -lt $deadline) {
        $proc.Refresh()
        if ($proc.HasExited) {
            Show-CrashDiagnostics
            throw "sm-ui exited before smoke test completed (exit $($proc.ExitCode))."
        }
        $title = $proc.MainWindowTitle
        if ($title -match 'SysMaster-Pro') { break }
        Start-Sleep -Milliseconds 250
    }
    if ($title -notmatch 'SysMaster-Pro') {
        Show-CrashDiagnostics
        throw 'sm-ui did not create a visible main window within 25 seconds.'
    }
    $version = (Get-Item $exe).VersionInfo
    if ($version.ProductVersion -notmatch [regex]::Escape($expected)) {
        throw "sm-ui version resource mismatch: expected $expected, got $($version.ProductVersion)."
    }
    Write-Output "PASS: sm-ui window '$title', version $($version.ProductVersion)."
    Invoke-ScreenNavigationSmoke -Proc $proc
}
finally {
    if ($null -ne $proc -and -not $proc.HasExited) {
        $null = $proc.CloseMainWindow()
        Start-Sleep -Seconds 2
        if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force }
        $proc.WaitForExit()
    }
}
