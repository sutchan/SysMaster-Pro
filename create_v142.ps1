# Create v142 directory as a junction to v144
$ErrorActionPreference = 'Continue'

$vsPath = 'E:\Program Files\Microsoft Visual Studio\18\Community'
$vcToolsPath = Join-Path $vsPath 'VC\Tools\MSVC'

Write-Host "=== Creating MSVC v142 Junction ===" -ForegroundColor Cyan

# Create junction from v14.29 (v142) to v14.44 (v144)
$v142Path = Join-Path $vcToolsPath '14.29.30133'
$v144Path = Join-Path $vcToolsPath '14.44.35207'

if (Test-Path $v142Path) {
    Write-Host "v142 path already exists: $v142Path" -ForegroundColor Yellow
} else {
    Write-Host "Creating junction: $v142Path -> $v144Path" -ForegroundColor Green
    
    # Try to create junction using mklink /J
    $result = cmd /c "mklink /J `"$v142Path`" `"$v144Path`"" 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Junction created successfully!" -ForegroundColor Green
    } else {
        Write-Host "Failed to create junction: $result" -ForegroundColor Red
        Write-Host "Trying alternative method..." -ForegroundColor Yellow
        
        # Alternative: copy the directory structure (may take time)
        # For now, let's just verify v144 works with proper env setup
    }
}

# Verify
Write-Host "`n=== Verification ===" -ForegroundColor Cyan
Get-ChildItem $vcToolsPath -Directory | ForEach-Object {
    $attrs = (Get-Item $_.FullName).Attributes
    $junction = if ($attrs -match 'ReparsePoint') { ' [JUNCTION]' } else { '' }
    Write-Host "  $($_.Name)$junction"
}

# Now let's try a completely different approach - use cmake directly
Write-Host "`n=== Checking CMake Availability ===" -ForegroundColor Cyan

# Check in VS 18 directory
$cmakePaths = @(
    'E:\Program Files\Microsoft Visual Studio\18\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe',
    'E:\Program Files\Microsoft Visual Studio\18\Community\VC\Tools\Llvm\bin\cmake.exe',
    'E:\Program Files (x86)\Microsoft Visual Studio\2022\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe'
)

foreach ($p in $cmakePaths) {
    if (Test-Path $p) {
        Write-Host "Found CMake: $p" -ForegroundColor Green
    }
}

# Check if LLVM/clang-cl is available
$clangPaths = @(
    'E:\Program Files\Microsoft Visual Studio\18\Community\VC\Tools\Llvm\bin\clang-cl.exe',
    'E:\Program Files\Microsoft Visual Studio\18\Community\VC\Tools\Llvm\bin\clang.exe'
)

Write-Host "`n=== Checking Clang ===" -ForegroundColor Cyan
foreach ($p in $clangPaths) {
    if (Test-Path $p) {
        Write-Host "Found Clang: $p" -ForegroundColor Green
    }
}
