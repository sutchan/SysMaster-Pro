# SysMaster Pro 冗余文件清理脚本
# 用于删除项目中不必要的冗余文件和临时文件

Write-Host "===== SysMaster Pro 冗余文件清理脚本 ====="

# 1. 设置需要清理的文件和目录
$foldersToClean = @(
    ".\bin",
    ".\obj",
    ".\publish-output",
    ".\dist"
)

$redundantFiles = @(
    ".\MinimalPerformanceMonitor.cs",
    "*.csproj.nuget.dgspec.json",
    "*.csproj.nuget.g.props",
    "*.csproj.nuget.g.targets"
)

$redundantExecutables = @(
    "MinimalPerformanceMonitor.exe",
    "SimpleApp.exe",
    "SimplePerformanceMonitor.exe",
    "SimpleSystemMonitor.exe",
    "TestApp.exe"
)

# 2. 清理构建输出目录
Write-Host "清理构建输出目录..."
foreach ($folder in $foldersToClean) {
    if (Test-Path $folder) {
        Write-Host "清理文件夹: $folder"
        Remove-Item $folder -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# 3. 清理冗余的项目文件
Write-Host "清理冗余的项目文件..."
foreach ($pattern in $redundantFiles) {
    Get-ChildItem -Path . -Filter $pattern -Recurse -ErrorAction SilentlyContinue | ForEach-Object {
        Write-Host "删除文件: $($_.FullName)"
        Remove-Item -Path $_.FullName -Force -ErrorAction SilentlyContinue
    }
}

# 4. 只保留主要的可执行文件，删除其他冗余的EXE
Write-Host "清理冗余的可执行文件..."
# 首先构建项目以确保有最新的输出
if (Test-Path ".\SysMasterPro.csproj") {
    Write-Host "构建项目以获取最新的可执行文件..."
    dotnet build -c Debug .\SysMasterPro.csproj
}

# 5. 清理临时文件和日志文件
Write-Host "清理临时文件和日志文件..."
Get-ChildItem -Path . -Filter "*.log" -Recurse -ErrorAction SilentlyContinue | ForEach-Object {
    Write-Host "删除日志文件: $($_.FullName)"
    Remove-Item -Path $_.FullName -Force -ErrorAction SilentlyContinue
}

Get-ChildItem -Path . -Filter "*.tmp" -Recurse -ErrorAction SilentlyContinue | ForEach-Object {
    Write-Host "删除临时文件: $($_.FullName)"
    Remove-Item -Path $_.FullName -Force -ErrorAction SilentlyContinue
}

# 6. 清理obj目录中的特定项目文件引用
Write-Host "清理obj目录中的冗余项目引用..."
$projectReferencesToClean = @(
    "TestApp",
    "SimpleApp",
    "MinimalPerformanceMonitor",
    "SimplePerformanceMonitor",
    "SimpleSystemMonitor",
    "ComponentTester",
    "TempApp"
)

# 先清空整个obj目录
if (Test-Path ".\obj") {
    Write-Host "清空obj目录..."
    Get-ChildItem -Path .\obj -Recurse -ErrorAction SilentlyContinue | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue
}

# 再创建必要的目录结构
if (!(Test-Path ".\obj\Debug\net6.0-windows")) {
    New-Item -ItemType Directory -Path .\obj\Debug\net6.0-windows -Force | Out-Null
    Write-Host "重新创建目录: .\obj\Debug\net6.0-windows"
}

# 7. 检查并删除主目录中的冗余源文件
Write-Host "检查并删除冗余源文件..."
$redundantSourceFiles = @(
    ".\MinimalPerformanceMonitor.cs"
)

foreach ($file in $redundantSourceFiles) {
    if (Test-Path $file) {
        Write-Host "删除冗余源文件: $file"
        Remove-Item -Path $file -Force -ErrorAction SilentlyContinue
    }
}

Write-Host "`n冗余文件清理完成!"
Write-Host "如果需要重新构建项目，请运行 CleanAndRebuild.ps1"

Read-Host "按Enter键退出..."