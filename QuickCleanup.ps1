# 简单的项目清理脚本

# 直接删除冗余文件
Remove-Item -Path "build_errors.txt", "new_build_errors.txt" -Force -ErrorAction SilentlyContinue

# 清理obj目录中的临时构建文件
Remove-Item -Path "obj\Debug" -Recurse -Force -ErrorAction SilentlyContinue

# 删除非主要项目的临时文件
Get-ChildItem -Path "obj" -Filter "*.csproj.nuget.*" -Exclude "SysMasterPro.csproj.nuget.*" | Remove-Item -Force -ErrorAction SilentlyContinue

# 清理bin目录中不需要的构建输出
Remove-Item -Path "bin\Debug\net6.0" -Recurse -Force -ErrorAction SilentlyContinue

# 清空应用程序日志文件
if (Test-Path "bin\Debug\net6.0-windows\app_log.txt") {
    "# SysMaster Pro 应用程序日志 (已清理)" | Out-File -FilePath "bin\Debug\net6.0-windows\app_log.txt" -Force
}

Write-Output "项目冗余文件清理完成！"