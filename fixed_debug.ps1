$appPath = 'e:\Dropbox\GitHub\SysMaster-Pro\build\windows\x64\runner\Release\sysmaster_pro.exe'
$logFile = 'e:\Dropbox\GitHub\SysMaster-Pro\app_debug.log'

# 确保日志文件可写
if (Test-Path $logFile) {
    try {
        Remove-Item $logFile -Force
        Write-Host "已删除旧日志文件"
    } catch {
        # 如果无法删除，使用临时文件名
        $logFile = 'e:\Dropbox\GitHub\SysMaster-Pro\app_debug_' + (Get-Date -Format 'yyyyMMdd_HHmmss') + '.log'
        Write-Host "无法删除旧日志文件，使用临时日志文件: $logFile"
    }
}

function Log-Message($message) {
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff'
    Write-Host "[$timestamp] $message"
    try {
        Add-Content -Path $logFile -Value "[$timestamp] $message" -Encoding UTF8
    } catch {
        Write-Host "警告: 无法写入日志文件: $_"
    }
}

Log-Message "开始详细调试应用程序..."
Log-Message "应用程序路径: $appPath"

# 检查文件是否存在
if (-not (Test-Path -Path $appPath)) {
    Log-Message "错误: 未找到可执行文件 $appPath"
    exit 1
}

# 获取文件信息
$fileInfo = Get-Item $appPath
Log-Message "可执行文件大小: $($fileInfo.Length) 字节"
Log-Message "最后修改时间: $($fileInfo.LastWriteTime)"

# 检查目录内容
Log-Message "\n检查Release目录内容..."
$releaseDir = Split-Path -Path $appPath -Parent
Get-ChildItem -Path $releaseDir -File | ForEach-Object {
    Log-Message "- $($_.Name) ($($_.Length) 字节)"
}

# 检查Flutter依赖文件是否存在
$requiredFiles = @(
    'flutter_windows.dll',
    'screen_retriever_plugin.dll',
    'window_manager_plugin.dll',
    'data/flutter_assets/FontManifest.json',
    'data/flutter_assets/NativeAssetsManifest.json'
)

Log-Message "\n检查关键Flutter依赖文件..."
foreach ($file in $requiredFiles) {
    $fullPath = Join-Path -Path $releaseDir -ChildPath $file
    if (Test-Path -Path $fullPath) {
        $fileInfo = Get-Item $fullPath
        Log-Message "✓ $file 存在 ($($fileInfo.Length) 字节)"
    } else {
        Log-Message "✗ 警告: $file 不存在!"
    }
}

# 尝试启动应用程序
Log-Message "\n尝试启动应用程序..."
try {
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $appPath
    $psi.UseShellExecute = $false
    $psi.RedirectStandardError = $true
    $psi.RedirectStandardOutput = $true
    $psi.CreateNoWindow = $false  # 显示窗口
    
    $process = [System.Diagnostics.Process]::Start($psi)
    Log-Message "应用程序已启动，进程ID: $($process.Id)"
    
    # 使用不同的变量名避免冲突
    $appOutput = $process.StandardOutput.ReadToEndAsync()
    $appError = $process.StandardError.ReadToEndAsync()
    
    # 等待最多10秒
    $process.WaitForExit(10000)  # 10秒超时
    
    if ($process.HasExited) {
        Log-Message "应用程序已退出，退出码: $($process.ExitCode)"
        
        # 检查特定的错误码
        if ($process.ExitCode -eq -1073741819) {
            Log-Message "错误码 -1073741819 (0xC0000005) 表示访问冲突 (内存访问错误)"
        }
        
        # 显示捕获的输出
        try {
            $outputContent = $appOutput.Result
            if ($outputContent) {
                Log-Message "\n标准输出 (前200字符):"
                Log-Message ($outputContent.Substring(0, [Math]::Min(200, $outputContent.Length)))
            }
            
            $errorContent = $appError.Result
            if ($errorContent) {
                Log-Message "\n错误输出 (前200字符):"
                Log-Message ($errorContent.Substring(0, [Math]::Min(200, $errorContent.Length)))
            }
        } catch {
            Log-Message "读取输出时出错: $_"
        }
    } else {
        Log-Message "成功! 应用程序在10秒内未退出，可能正在正常运行。"
        Log-Message "请检查是否有应用程序窗口显示。"
        
        try {
            $process.Kill()
            Log-Message "已关闭应用程序进程以便进一步调试"
        } catch {
            Log-Message "关闭应用程序时出错: $_"
        }
    }
    
    $process.Dispose()
} catch {
    Log-Message "启动应用程序时发生错误: $($_.Exception.Message)"
}

Log-Message "\n调试完成，请查看日志文件: $logFile"
Log-Message "\n建议的下一步操作:"
Log-Message "1. 检查Flutter SDK和Visual Studio是否正确安装"
Log-Message "2. 尝试使用 'flutter doctor' 检查环境问题"
Log-Message "3. 使用Dependency Walker工具检查DLL依赖关系"
Log-Message "4. 考虑在项目中添加更多日志输出以定位问题"