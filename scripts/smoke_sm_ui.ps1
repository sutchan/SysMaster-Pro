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
}
finally {
    if ($null -ne $proc -and -not $proc.HasExited) {
        $null = $proc.CloseMainWindow()
        Start-Sleep -Seconds 2
        if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force }
        $proc.WaitForExit()
    }
}
