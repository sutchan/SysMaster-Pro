<#
.SYNOPSIS
构建SysMaster Pro项目并将所有平台的构建输出统一到output目录下。

.DESCRIPTION
此脚本用于构建SysMaster Pro项目的各个平台版本，并将构建输出统一管理到output目录下，
方便统一管理和分发构建产物。

.AUTHOR
SutChan

.EXAMPLE
  .\build_all.ps1 -Platform windows
  构建Windows平台版本
  
  .EXAMPLE
  .\build_all.ps1 -Platform all
  构建所有平台版本
#>

param (
    [ValidateSet('windows', 'android', 'ios', 'macos', 'linux', 'web', 'all')]
    [string]$Platform = 'windows',
    
    [ValidateSet('debug', 'release', 'profile')]
    [string]$BuildMode = 'release',
    
    [switch]$Clean = $false
)

# 设置项目根目录和输出目录
$PROJECT_ROOT = $PSScriptRoot
$OUTPUT_DIR = Join-Path $PROJECT_ROOT 'output'

# 确保output目录存在
if (-not (Test-Path -Path $OUTPUT_DIR)) {
    Write-Host "创建输出目录: $OUTPUT_DIR"
    New-Item -Path $OUTPUT_DIR -ItemType Directory -Force | Out-Null
}

# 清理函数
function Clean-Builds {
    Write-Host "清理构建文件..."
    
    # 清理output目录（统一的输出目录）
    if (Test-Path -Path $OUTPUT_DIR) {
        Get-ChildItem -Path $OUTPUT_DIR -Exclude '.gitkeep' | Remove-Item -Recurse -Force
    }
    
    # 清理Flutter默认的build目录
    $flutterBuildDir = Join-Path $PROJECT_ROOT 'build'
    if (Test-Path -Path $flutterBuildDir) {
        Get-ChildItem -Path $flutterBuildDir -Exclude '.gitkeep' | Remove-Item -Recurse -Force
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
    
    # 创建build目录作为输出目录
    $outputDir = Join-Path $PROJECT_ROOT 'build' | Join-Path -ChildPath 'windows'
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
        # Flutter在Windows上默认使用大写的Release目录
        # 确保使用正确的大小写路径
        $sourceDir = Join-Path -Path $PROJECT_ROOT -ChildPath 'build' | Join-Path -ChildPath 'windows' | Join-Path -ChildPath 'x64' | Join-Path -ChildPath 'runner' | Join-Path -ChildPath $BuildMode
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
    Write-Host "开始构建Android平台..."
    
    try {
        # 创建统一的输出目录结构
        $outputDir = Join-Path $PROJECT_ROOT 'output' | Join-Path -ChildPath 'android'
        if (-not (Test-Path -Path $outputDir)) {
            New-Item -Path $outputDir -ItemType Directory -Force | Out-Null
        }
        
        # 检查Android环境是否正常
        $doctorOutput = flutter doctor -v
        if ($doctorOutput -match "cmdline-tools component is missing" -or $doctorOutput -match "Android license status unknown") {
            Write-Host "Android环境配置不完整: 缺少cmdline-tools组件或Android许可证未接受。请运行 'flutter doctor --android-licenses' 并安装必要组件。" -ForegroundColor Yellow
            Write-Host "跳过Android平台构建。" -ForegroundColor Yellow
            return 0
        }
        
        # 执行构建命令
        $flutterCmd = "flutter build apk --$BuildMode"
        Write-Host "执行命令: $flutterCmd"
        Invoke-Expression $flutterCmd
        
        # 检查构建是否成功
        if ($LASTEXITCODE -eq 0) {
            # 复制构建产物到build目录
            $sourceDir = Join-Path -Path $PROJECT_ROOT -ChildPath 'build' | Join-Path -ChildPath 'app' | Join-Path -ChildPath 'outputs' | Join-Path -ChildPath 'apk'
            if (Test-Path -Path $sourceDir) {
                Copy-Item -Path "$sourceDir\*" -Destination $outputDir -Recurse -Force
                Write-Host "Android构建完成，输出目录: $outputDir"
                return 0
            } else {
                Write-Warning "未找到Android构建产物: $sourceDir"
                return 1
            }
        } else {
            Write-Error "Android构建失败，退出代码: $LASTEXITCODE"
            return 1
        }
    } catch {
        Write-Error "Android构建过程中发生错误: $_"
        return 1
    }
}

# 构建Web平台
function Build-Web {
    Write-Host "构建Web平台..."
    
    # 创建单独的输出目录，避免与Flutter默认构建目录冲突
    $outputDir = Join-Path $PROJECT_ROOT 'output' | Join-Path -ChildPath 'web'
    if (-not (Test-Path -Path $outputDir)) {
        New-Item -Path $outputDir -ItemType Directory -Force | Out-Null
    }
    
    # 执行Flutter构建命令
    $flutterCmd = "flutter build web --$BuildMode"
    Write-Host "执行命令: $flutterCmd"
    Invoke-Expression $flutterCmd
    
    # 检查构建是否成功
    if ($LASTEXITCODE -eq 0) {
        # 复制构建产物到单独的输出目录
        $sourceDir = Join-Path -Path $PROJECT_ROOT -ChildPath 'build' | Join-Path -ChildPath 'web'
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
    # 检查操作系统是否支持macOS构建
    if ($env:OS -notlike '*macOS*') {
        Write-Host "当前操作系统不支持macOS平台构建，跳过..." -ForegroundColor Yellow
        return
    }
    
    Write-Host "构建macOS平台..."
    
    # 创建统一的输出目录结构
    $outputDir = Join-Path $PROJECT_ROOT 'output' | Join-Path -ChildPath 'macos'
    if (-not (Test-Path -Path $outputDir)) {
        New-Item -Path $outputDir -ItemType Directory -Force | Out-Null
    }
    
    # 执行Flutter构建命令
    $flutterCmd = "flutter build macos --$BuildMode"
    Write-Host "执行命令: $flutterCmd"
    Invoke-Expression $flutterCmd
    
    # 检查构建是否成功
    if ($LASTEXITCODE -eq 0) {
        # 复制构建产物到统一的输出目录
        $sourceDir = Join-Path -Path $PROJECT_ROOT -ChildPath 'build' | Join-Path -ChildPath 'macos' | Join-Path -ChildPath 'Build' | Join-Path -ChildPath 'Products' | Join-Path -ChildPath $BuildMode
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
    # 检查操作系统是否支持Linux构建
    if ($env:OS -notlike '*Linux*') {
        Write-Host "当前操作系统不支持Linux平台构建，跳过..." -ForegroundColor Yellow
        return
    }
    
    Write-Host "构建Linux平台..."
    
    # 创建统一的输出目录结构
    $outputDir = Join-Path $PROJECT_ROOT 'output' | Join-Path -ChildPath 'linux'
    if (-not (Test-Path -Path $outputDir)) {
        New-Item -Path $outputDir -ItemType Directory -Force | Out-Null
    }
    
    # 执行Flutter构建命令
    $flutterCmd = "flutter build linux --$BuildMode"
    Write-Host "执行命令: $flutterCmd"
    Invoke-Expression $flutterCmd
    
    # 检查构建是否成功
    if ($LASTEXITCODE -eq 0) {
        # 复制构建产物到统一的输出目录
        $sourceDir = Join-Path -Path $PROJECT_ROOT -ChildPath 'build' | Join-Path -ChildPath 'linux' | Join-Path -ChildPath 'x64' | Join-Path -ChildPath $BuildMode.ToLower() | Join-Path -ChildPath 'bundle'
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
            # 检查当前操作系统
            $isWindows = $env:OS -like '*Windows*'
            $isMacOS = $env:OS -like '*macOS*'
            $isLinux = $env:OS -like '*Linux*'
            
            # 在所有平台上构建Windows、Android和Web
            if ($isWindows) {
                Write-Host "在Windows环境下构建支持的平台..."
                Build-Windows
                Build-Android
                Build-Web
            } elseif ($isMacOS) {
                Write-Host "在macOS环境下构建所有平台..."
                Build-Windows
                Build-Android
                Build-Web
                Build-iOS
                Build-macOS
                # 尝试在macOS上构建Linux（可能需要额外工具）
                Build-Linux
            } elseif ($isLinux) {
                Write-Host "在Linux环境下构建支持的平台..."
                Build-Windows
                Build-Android
                Build-Web
                Build-Linux
            } else {
                # 默认行为
                Build-Windows
                Build-Android
                Build-Web
                # 尝试构建其他平台，但可能会失败
                Build-iOS
                Build-macOS
                Build-Linux
            }
        }
    }
    
    Write-Host "===== 构建过程结束 ====="
}

# 执行主函数
Main