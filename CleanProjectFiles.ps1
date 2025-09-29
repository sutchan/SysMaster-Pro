# 清理SysMaster-Pro项目冗余文件脚本
# 注意：运行前请确保项目已关闭

# 设置项目根目录
$ProjectRoot = "$PSScriptRoot"

Write-Host "开始清理SysMaster-Pro项目中的冗余文件..."

# 1. 删除构建错误日志文件
Write-Host "\n删除构建错误日志文件："
$LogFiles = @(
    "$ProjectRoot\build_errors.txt",
    "$ProjectRoot\new_build_errors.txt"
)

foreach ($File in $LogFiles) {
    if (Test-Path $File) {
        Write-Host "  - 删除 $File"
        Remove-Item $File -Force
    } else {
        Write-Host "  - 未找到 $File"
    }
}

# 2. 清理obj目录中的临时构建文件
Write-Host "\n清理obj目录中的临时构建文件："

# 删除obj/Debug目录
$DebugObjDir = "$ProjectRoot\obj\Debug"
if (Test-Path $DebugObjDir) {
    Write-Host "  - 删除 $DebugObjDir"
    Remove-Item $DebugObjDir -Recurse -Force
}

# 删除非主要项目的临时文件
$TempProjectFiles = Get-ChildItem -Path "$ProjectRoot\obj" -Filter "*.csproj.nuget.*" -Exclude "SysMasterPro.csproj.nuget.*"
foreach ($File in $TempProjectFiles) {
    Write-Host "  - 删除 $($File.Name)"
    Remove-Item $File.FullName -Force
}

# 3. 清理bin目录中不需要的构建输出
Write-Host "\n清理bin目录中不需要的构建输出："

# 删除bin/Debug/net6.0目录（保留net6.0-windows）
$Net6Dir = "$ProjectRoot\bin\Debug\net6.0"
if (Test-Path $Net6Dir) {
    Write-Host "  - 删除 $Net6Dir"
    Remove-Item $Net6Dir -Recurse -Force
}

# 4. 可选：删除旧的日志文件
$AppLogFile = "$ProjectRoot\bin\Debug\net6.0-windows\app_log.txt"
if (Test-Path $AppLogFile) {
    Write-Host "\n可选：清空应用程序日志文件，保留文件结构"
    "# SysMaster Pro 应用程序日志 (已清理)" | Out-File -FilePath $AppLogFile -Force
}

Write-Host "\n冗余文件清理完成！"
Write-Host "\n注意：这些文件都是临时构建产物或日志文件，删除后不会影响项目功能，下次构建时会自动重新生成必要的文件。"