param(
    [string]$VsPath = "",
    [string]$arch = "x64"
)

function Find-VisualStudio {
    $possiblePaths = @(
        # VS 2022
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Enterprise",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Professional",
        "${env:ProgramFiles}\Microsoft Visual Studio\2022\Community",
        "${env:ProgramFiles} (x86)\Microsoft Visual Studio\2022\Enterprise",
        "${env:ProgramFiles} (x86)\Microsoft Visual Studio\2022\Professional",
        "${env:ProgramFiles} (x86)\Microsoft Visual Studio\2022\Community",
        # VS 2019
        "${env:ProgramFiles}\Microsoft Visual Studio\2019\Enterprise",
        "${env:ProgramFiles}\Microsoft Visual Studio\2019\Professional",
        "${env:ProgramFiles}\Microsoft Visual Studio\2019\Community",
        "${env:ProgramFiles} (x86)\Microsoft Visual Studio\2019\Enterprise",
        "${env:ProgramFiles} (x86)\Microsoft Visual Studio\2019\Professional",
        "${env:ProgramFiles} (x86)\Microsoft Visual Studio\2019\Community",
        # VS 2017
        "${env:ProgramFiles}\Microsoft Visual Studio\2017\Enterprise",
        "${env:ProgramFiles}\Microsoft Visual Studio\2017\Professional",
        "${env:ProgramFiles}\Microsoft Visual Studio\2017\Community",
        "${env:ProgramFiles} (x86)\Microsoft Visual Studio\2017\Enterprise",
        "${env:ProgramFiles} (x86)\Microsoft Visual Studio\2017\Professional",
        "${env:ProgramFiles} (x86)\Microsoft Visual Studio\2017\Community"
    )

    foreach ($path in $possiblePaths) {
        if (Test-Path "$path\Common7\Tools\VsDevCmd.bat") {
            return $path
        }
    }

    # 检查环境变量
    if ($env:VSINSTALLDIR -and (Test-Path "$env:VSINSTALLDIR\Common7\Tools\VsDevCmd.bat")) {
        return $env:VSINSTALLDIR
    }

    return $null
}

# 如果未提供路径，则自动查找
if (-not $VsPath) {
    $VsPath = Find-VisualStudio
    if (-not $VsPath) {
        Write-Host "Error: Cannot find Visual Studio installation" -ForegroundColor Red
        Write-Host "Please install Visual Studio or provide the installation path" -ForegroundColor Yellow
        exit 1
    }
    Write-Host "Found Visual Studio at: $VsPath" -ForegroundColor Green
}

# 验证路径
$vsDevCmd = "$VsPath\Common7\Tools\VsDevCmd.bat"
if (-not (Test-Path $vsDevCmd)) {
    Write-Host "Error: VsDevCmd.bat not found at $vsDevCmd" -ForegroundColor Red
    exit 1
}

# 设置环境变量
$vsVars = "$VsPath\VC\Auxiliary\Build\Microsoft.VCToolsVersion.default.txt"
if (Test-Path $vsVars) {
    $toolsetVersion = Get-Content $vsVars | Select-Object -First 1
    $vcVars = "$VsPath\VC\Tools\MSVC\$toolsetVersion\bin\Host$($arch)\$arch"
    if (Test-Path $vcVars) {
        $env:Path = "$vcVars;$env:Path"
        Write-Host "Added to PATH: $vcVars"
    }
}

$env:VSINSTALLDIR = $VsPath
$env:VCINSTALLDIR = "$VsPath\VC"

flutter build windows --release --target lib\c_drive_cleaner_main.dart
