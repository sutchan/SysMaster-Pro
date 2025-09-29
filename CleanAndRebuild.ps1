# SysMaster Pro 清理和重建脚本
# 用于清理旧的构建输出并生成修复后的exe文件

Write-Host "===== SysMaster Pro 清理和重建脚本 ====="

# 1. 清理之前的构建输出
Write-Host "清理旧的构建输出..."
$foldersToClean = @(".\bin", ".\obj", ".\publish-output", ".\dist")
foreach ($folder in $foldersToClean) {
    if (Test-Path $folder) {
        Write-Host "清理文件夹: $folder"
        Remove-Item $folder -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# 2. 确保必要的目录存在
Write-Host "创建必要的目录..."
$directoriesToCreate = @(".\Data")
foreach ($dir in $directoriesToCreate) {
    if (!(Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "创建目录: $dir"
    }
}

# 3. 检查项目文件是否存在
if (!(Test-Path ".\SysMasterPro.csproj")) {
    Write-Host "错误: 找不到项目文件 SysMasterPro.csproj"
    Write-Host "请确保在正确的目录中运行此脚本"
    Read-Host "按Enter键退出..."
    exit 1
}

# 4. 构建项目（Debug模式）
Write-Host "正在构建项目（Debug模式）..."
dotnet build -c Debug .\SysMasterPro.csproj
if ($LASTEXITCODE -ne 0) {
    Write-Host "构建失败，请查看错误信息"
    Read-Host "按Enter键退出..."
    exit 1
}

# 5. 发布独立可执行文件
Write-Host "正在发布独立可执行文件..."
$publishOutputDir = ".\publish-output"
dotnet publish -c Debug -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true `
    -p:PublishTrimmed=false -p:SelfContained=true -r win-x64 `
    -o "$publishOutputDir"

if ($LASTEXITCODE -ne 0) {
    Write-Host "发布失败，请查看错误信息"
    Read-Host "按Enter键退出..."
    exit 1
}

# 6. 复制必要的文件到发布目录
Write-Host "复制必要的文件..."
$filesToCopy = @(".\config.json")
foreach ($file in $filesToCopy) {
    if (Test-Path $file) {
        $fileName = Split-Path $file -Leaf
        Copy-Item $file -Destination "$publishOutputDir\$fileName" -Force
        Write-Host "已复制: $file -> $publishOutputDir\$fileName"
    }
}

# 7. 验证输出文件
$exePath = "$publishOutputDir\SysMasterPro.exe"
if (Test-Path $exePath) {
    Write-Host "成功! 修复后的可执行文件已生成: $exePath"
    Write-Host ("文件大小: {0:F2} MB" -f ((Get-Item $exePath).Length / 1MB))
} else {
    Write-Host "警告: 未找到生成的可执行文件"
}

Write-Host "`n清理和重建过程已完成!"
Write-Host "可以通过以下方式运行应用程序:" 
Write-Host "1. 双击 $exePath"
Write-Host "2. 运行 DebugPublishExe.bat"

Read-Host "按Enter键退出..."