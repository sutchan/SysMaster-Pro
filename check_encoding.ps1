param(
    [string]$Path
)

if (-not (Test-Path $Path)) {
    Write-Output "Error: File '$Path' not found."
    exit 1
}

$bytes = Get-Content -Path $Path -Encoding Byte -ReadCount 3
$hasBOM = $false
if ($bytes.Length -ge 3) {
    if ($bytes[0] -eq 239 -and $bytes[1] -eq 187 -and $bytes[2] -eq 191) {
        $hasBOM = $true
    }
}

$content = Get-Content -Path $Path -Raw
$hasCRLF = $content.Contains("`r`n")
$hasLF = $content.Contains("`n")

Write-Output "File: $Path"
Write-Output "Encoding: $(if ($hasBOM) { 'UTF-8 with BOM' } else { 'UTF-8 without BOM' })"
Write-Output "Line endings: $(if ($hasCRLF) { 'Windows CRLF' } elseif ($hasLF) { 'Unix LF' } else { 'Unknown' })"

if ($hasBOM -or $hasCRLF) {
    exit 1
} else {
    exit 0
}