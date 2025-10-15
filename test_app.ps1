$appPath = 'e:\Dropbox\GitHub\SysMaster-Pro\build\windows\x64\runner\Release\sysmaster_pro.exe'
Write-Host "尝试运行应用程序: $appPath"

if (Test-Path -Path $appPath) {
    Write-Host "可执行文件存在，尝试启动..."
    
    try {
        # 使用ProcessStartInfo和Process来更好地控制和捕获输出
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = $appPath
        $psi.UseShellExecute = $false
        $psi.RedirectStandardError = $true
        $psi.RedirectStandardOutput = $true
        
        $process = [System.Diagnostics.Process]::Start($psi)
        
        # 异步读取输出
        $outputTask = $process.StandardOutput.ReadToEndAsync()
        $errorTask = $process.StandardError.ReadToEndAsync()
        
        Write-Host "应用程序已启动，进程ID: $($process.Id)"
        Write-Host "等待应用程序窗口显示..."
        
        # 等待一段时间，让窗口有机会显示
        Start-Sleep -Seconds 5
        
        # 检查进程是否仍在运行
        if (!$process.HasExited) {
            Write-Host "成功! 应用程序正在运行。"
            Write-Host "如果您能看到应用程序窗口，说明问题已解决。"
            Write-Host "按Enter键继续..."
            Read-Host
        } else {
            Write-Host "警告: 应用程序已退出，退出码: $($process.ExitCode)"
            
            # 显示捕获的输出
            $output = $outputTask.Result
            $error = $errorTask.Result
            
            if ($output) {
                Write-Host "\n标准输出:"
                Write-Host $output
            }
            
            if ($error) {
                Write-Host "\n错误输出:"
                Write-Host $error
            }
        }
        
        # 清理进程资源
        $process.Dispose()
    } catch {
        Write-Host "启动应用程序时发生错误: $_"
    }
} else {
    Write-Host "错误: 未找到可执行文件 $appPath"
}