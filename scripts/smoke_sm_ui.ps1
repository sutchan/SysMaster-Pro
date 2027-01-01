param(
    [Parameter(Mandatory = $true)]
    [string]$ExePath
)

$ErrorActionPreference = 'Stop'
$exe = (Resolve-Path $ExePath).Path
$root = Split-Path (Split-Path (Split-Path $exe -Parent) -Parent) -Parent
$expected = (Get-Content (Join-Path $root 'VERSION') -Raw).Trim()
$proc = $null
try {
    $proc = Start-Process -FilePath $exe -PassThru
    $deadline = (Get-Date).AddSeconds(20)
    $title = ''
    while ((Get-Date) -lt $deadline) {
        $proc.Refresh()
        if ($proc.HasExited) {
            throw "sm-ui exited before smoke test completed (exit $($proc.ExitCode))."
        }
        $title = $proc.MainWindowTitle
        if ($title -match 'SysMaster-Pro') { break }
        Start-Sleep -Milliseconds 250
    }
    if ($title -notmatch 'SysMaster-Pro') {
        throw 'sm-ui did not create a visible main window within 20 seconds.'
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
