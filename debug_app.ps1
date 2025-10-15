$appPath = 'e:\Dropbox\GitHub\SysMaster-Pro\build\windows\x64\runner\Release\sysmaster_pro.exe'
Write-Host "检查可执行文件: $appPath"
if (Test-Path -Path $appPath) {
    Write-Host "可执行文件存在，大小: $(Get-Item $appPath).Length 字节"
    Write-Host "尝试启动应用程序并捕获错误..."
    
    # 使用try-catch捕获任何启动错误
    try {
        $process = Start-Process -FilePath $appPath -PassThru -NoNewWindow -Wait
        Write-Host "应用程序退出代码: $($process.ExitCode)"
        
        # 如果应用程序很快退出，可能是崩溃了，尝试使用WinDbg或其他工具查看
        if ($process.ExitCode -ne 0) {
            Write-Host "警告: 应用程序以非零退出码退出"
        }
    } catch {
        Write-Host "启动应用程序时发生错误: $_"
    }
    
    # 检查是否有DLL缺失
    Write-Host "\n检查DLL依赖关系..."
    # 使用dumpbin工具(Visual Studio)检查依赖关系
    try {
        $dumpbin = "$env:VSINSTALLDIR\VC\Tools\MSVC\current\bin\Hostx64\x64\dumpbin.exe"
        if (Test-Path $dumpbin) {
            & $dumpbin /dependents $appPath
        } else {
            Write-Host "未找到dumpbin工具，请安装Visual Studio以获取更详细的依赖信息"
        }
    } catch {
        Write-Host "检查DLL依赖关系时出错: $_"
    }
} else {
    Write-Host "错误: 未找到可执行文件 $appPath"
}