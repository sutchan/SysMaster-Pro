<#
.SYNOPSIS
构建SysMaster Pro项目并将所有平台的构建输出统一到build目录下。

.DESCRIPTION
此脚本用于构建SysMaster Pro项目的各个平台版本，并将构建输出统一管理到build目录下，
遵循项目文档中"build目录用于存放项目构建文件"的规定。

.AUTHOR
SutChan

.EXAMPLE
.uild_all.ps1 -Platform windows
构建Windows平台版本

.EXAMPLE
.uild_all.ps1 -Platform all
构建所有平台版本
#>

param (
    [ValidateSet('windows', 'android', 'ios', 'macos', 'linux', 'web', 'all')]
    [string]$Platform = 'windows',
    
    [ValidateSet('debug', 'release', 'profile')]
    [string]$BuildMode = 'release',
    
    [switch]$Clean = $false
)

# 设置构建目录和项目根目录
$PROJECT_ROOT = $PSScriptRoot
$BUILD_DIR = Join-Path $PROJECT_ROOT 'build'

# 确保build目录存在
if (-not (Test-Path -Path $BUILD_DIR)) {
    Write-Host "创建构建目录: $BUILD_DIR"
    New-Item -Path $BUILD_DIR -ItemType Directory -Force | Out-Null
}

# 清理函数
function Clean-Builds {
    Write-Host "清理构建文件..."
    
    # 清理build目录
    if (Test-Path -Path $BUILD_DIR) {
        Get-ChildItem -Path $BUILD_DIR -Exclude '.gitkeep' | Remove-Item -Recurse -Force
    }
    
    # 清理各平台特定的构建目录
    $platforms = @('windows', 'android', 'ios', 'macos', 'linux', 'web')
    foreach ($platform in $platforms) {
        $platformBuildDir = Join-Path $PROJECT_ROOT $platform 'build'
        if (Test-Path -Path $platformBuildDir) {
            Remove-Item -Path $platformBuildDir -Recurse -Force
        }
    }
    
    Write-Host "清理完成。"
}

# 构建Windows平台
function Build-Windows {
    Write-Host "构建Windows平台..."
    
    $outputDir = Join-Path $BUILD_DIR 'windows'
    if (-not (Test-Path -Path $outputDir)) {
        New-Item -Path $outputDir -ItemType Directory -Force | Out-Null
    }
    
    # 执行Flutter构建命令
    $flutterCmd = "flutter build windows --$BuildMode"
    Write-Host "执行命令: $flutterCmd"
    Invoke-Expression $flutterCmd
    
    # 检查构建是否成功
    if ($LASTEXITCODE -eq 0) {
        # 复制构建产物到build目录
        $sourceDir = Join-Path $PROJECT_ROOT 'build' 'windows' 'x64' $BuildMode
        if (Test-Path -Path $sourceDir) {
            Copy-Item -Path "$sourceDir\*" -Destination $outputDir -Recurse -Force
            Write-Host "Windows构建完成，输出目录: $outputDir"
        } else {
            Write-Warning "未找到Windows构建产物: $sourceDir"
        }
    } else {
        Write-Error "Windows构建失败，退出代码: $LASTEXITCODE"
    }
}

# 构建Android平台
function Build-Android {
    Write-Host "构建Android平台..."
    
    $outputDir = Join-Path $BUILD_DIR 'android'
    if (-not (Test-Path -Path $outputDir)) {
        New-Item -Path $outputDir -ItemType Directory -Force | Out-Null
    }
    
    # 执行Flutter构建命令
    $flutterCmd = "flutter build apk --$BuildMode"
    Write-Host "执行命令: $flutterCmd"
    Invoke-Expression $flutterCmd
    
    # 检查构建是否成功
    if ($LASTEXITCODE -eq 0) {
        # 复制构建产物到build目录
        $sourceDir = Join-Path $PROJECT_ROOT 'build' 'app' 'outputs' 'apk'
        if (Test-Path -Path $sourceDir) {
            Copy-Item -Path "$sourceDir\*" -Destination $outputDir -Recurse -Force
            Write-Host "Android构建完成，输出目录: $outputDir"
        } else {
            Write-Warning "未找到Android构建产物: $sourceDir"
        }
    } else {
        Write-Error "Android构建失败，退出代码: $LASTEXITCODE"
    }
}

# 构建Web平台
function Build-Web {
    Write-Host "构建Web平台..."
    
    $outputDir = Join-Path $BUILD_DIR 'web'
    if (-not (Test-Path -Path $outputDir)) {
        New-Item -Path $outputDir -ItemType Directory -Force | Out-Null
    }
    
    # 执行Flutter构建命令
    $flutterCmd = "flutter build web --$BuildMode"
    Write-Host "执行命令: $flutterCmd"
    Invoke-Expression $flutterCmd
    
    # 检查构建是否成功
    if ($LASTEXITCODE -eq 0) {
        # 复制构建产物到build目录
        $sourceDir = Join-Path $PROJECT_ROOT 'build' 'web'
        if (Test-Path -Path $sourceDir) {
            Copy-Item -Path "$sourceDir\*" -Destination $outputDir -Recurse -Force
            Write-Host "Web构建完成，输出目录: $outputDir"
        } else {
            Write-Warning "未找到Web构建产物: $sourceDir"
        }
    } else {
        Write-Error "Web构建失败，退出代码: $LASTEXITCODE"
    }
}

# 构建iOS平台
function Build-iOS {
    Write-Host "构建iOS平台..."
    
    $outputDir = Join-Path $BUILD_DIR 'ios'
    if (-not (Test-Path -Path $outputDir)) {
        New-Item -Path $outputDir -ItemType Directory -Force | Out-Null
    }
    
    # 注意：iOS构建通常需要在macOS上进行
    if ($env:OS -notlike '*macOS*') {
        Write-Warning "iOS构建通常需要在macOS环境中进行，当前环境可能不支持完整构建。"
    }
    
    # 执行Flutter构建命令
    $flutterCmd = "flutter build ios --$BuildMode --no-codesign"
    Write-Host "执行命令: $flutterCmd"
    Invoke-Expression $flutterCmd
    
    # 检查构建是否成功
    if ($LASTEXITCODE -eq 0) {
        Write-Host "iOS构建完成，如需获取.ipa文件，请在macOS上使用Xcode进行后续操作。"
    } else {
        Write-Error "iOS构建失败，退出代码: $LASTEXITCODE"
    }
}

# 构建macOS平台
function Build-macOS {
    Write-Host "构建macOS平台..."
    
    $outputDir = Join-Path $BUILD_DIR 'macos'
    if (-not (Test-Path -Path $outputDir)) {
        New-Item -Path $outputDir -ItemType Directory -Force | Out-Null
    }
    
    # 注意：macOS构建通常需要在macOS上进行
    if ($env:OS -notlike '*macOS*') {
        Write-Warning "macOS构建通常需要在macOS环境中进行，当前环境可能不支持完整构建。"
    }
    
    # 执行Flutter构建命令
    $flutterCmd = "flutter build macos --$BuildMode"
    Write-Host "执行命令: $flutterCmd"
    Invoke-Expression $flutterCmd
    
    # 检查构建是否成功
    if ($LASTEXITCODE -eq 0) {
        # 复制构建产物到build目录
        $sourceDir = Join-Path $PROJECT_ROOT 'build' 'macos' 'Build' 'Products' $BuildMode
        if (Test-Path -Path $sourceDir) {
            Copy-Item -Path "$sourceDir\*" -Destination $outputDir -Recurse -Force
            Write-Host "macOS构建完成，输出目录: $outputDir"
        } else {
            Write-Warning "未找到macOS构建产物: $sourceDir"
        }
    } else {
        Write-Error "macOS构建失败，退出代码: $LASTEXITCODE"
    }
}

# 构建Linux平台
function Build-Linux {
    Write-Host "构建Linux平台..."
    
    $outputDir = Join-Path $BUILD_DIR 'linux'
    if (-not (Test-Path -Path $outputDir)) {
        New-Item -Path $outputDir -ItemType Directory -Force | Out-Null
    }
    
    # 执行Flutter构建命令
    $flutterCmd = "flutter build linux --$BuildMode"
    Write-Host "执行命令: $flutterCmd"
    Invoke-Expression $flutterCmd
    
    # 检查构建是否成功
    if ($LASTEXITCODE -eq 0) {
        # 复制构建产物到build目录
        $sourceDir = Join-Path $PROJECT_ROOT 'build' 'linux' 'x64' 'release' 'bundle'
        if (Test-Path -Path $sourceDir) {
            Copy-Item -Path "$sourceDir\*" -Destination $outputDir -Recurse -Force
            Write-Host "Linux构建完成，输出目录: $outputDir"
        } else {
            Write-Warning "未找到Linux构建产物: $sourceDir"
        }
    } else {
        Write-Error "Linux构建失败，退出代码: $LASTEXITCODE"
    }
}

# 主函数
function Main {
    Write-Host "===== SysMaster Pro 构建脚本 ====="
    Write-Host "构建模式: $BuildMode"
    Write-Host "目标平台: $Platform"
    
    # 如果指定了清理选项
    if ($Clean) {
        Clean-Builds
    }
    
    # 根据指定的平台执行构建
    switch ($Platform) {
        'windows' { Build-Windows }
        'android' { Build-Android }
        'ios' { Build-iOS }
        'macos' { Build-macOS }
        'linux' { Build-Linux }
        'web' { Build-Web }
        'all' {
            Build-Windows
            Build-Android
            Build-Web
            # 尝试构建其他平台，但在Windows环境中可能会失败
            Build-iOS
            Build-macOS
            Build-Linux
        }
    }
    
    Write-Host "===== 构建过程结束 ====="
}

# 执行主函数
Main