$appPath = 'e:\Dropbox\GitHub\SysMaster-Pro\build\windows\x64\runner\Release\sysmaster_pro.exe'
$logFile = 'e:\Dropbox\GitHub\SysMaster-Pro\app_debug.log'

# 清理之前的日志
if (Test-Path $logFile) {
    Remove-Item $logFile -Force
}

function Log-Message($message) {
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss.fff'
    Write-Host "[$timestamp] $message"
    Add-Content -Path $logFile -Value "[$timestamp] $message"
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

# 检查环境变量
Log-Message "\n检查PATH环境变量中的关键目录..."
$pathDirs = $env:PATH -split ';'
$requiredDirs = @('C:\Windows\System32', 'C:\Windows')
foreach ($dir in $requiredDirs) {
    if ($pathDirs -contains $dir) {
        Log-Message "✓ $dir 存在于PATH中"
    } else {
        Log-Message "✗ 警告: $dir 不在PATH中"
    }
}

# 使用Process Monitor方式捕获应用程序启动
Log-Message "\n尝试启动应用程序并捕获详细信息..."
$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = $appPath
$psi.UseShellExecute = $false
$psi.RedirectStandardError = $true
$psi.RedirectStandardOutput = $true
$psi.CreateNoWindow = $false  # 显示窗口以便观察

try {
    $process = [System.Diagnostics.Process]::Start($psi)
    Log-Message "应用程序已启动，进程ID: $($process.Id)"
    
    # 异步读取输出
    $outputTask = $process.StandardOutput.ReadToEndAsync()
    $errorTask = $process.StandardError.ReadToEndAsync()
    
    # 设置计时器，如果应用程序在30秒内未退出，则认为它在运行
    $timeout = 30
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    
    while (!$process.HasExited -and $stopwatch.Elapsed.TotalSeconds -lt $timeout) {
        Start-Sleep -Milliseconds 500
        Log-Message "应用程序仍在运行 (已运行 $($stopwatch.Elapsed.TotalSeconds.ToString('0.0')) 秒)"
    }
    
    if ($process.HasExited) {
        Log-Message "应用程序已退出，退出码: $($process.ExitCode)"
        
        # 显示捕获的输出
        $output = $outputTask.Result
        $error = $errorTask.Result
        
        if ($output) {
            Log-Message "\n标准输出:"
            Add-Content -Path $logFile -Value "\n标准输出:\n$output"
        }
        
        if ($error) {
            Log-Message "\n错误输出:"
            Add-Content -Path $logFile -Value "\n错误输出:\n$error"
        }
        
        # 检查Windows事件日志中是否有相关错误
        Log-Message "\n检查Windows事件日志中的应用程序错误..."
        try {
            $events = Get-WinEvent -FilterHashtable @{LogName='Application'; Level=2; StartTime=(Get-Date).AddMinutes(-5)} -ErrorAction SilentlyContinue
            if ($events) {
                Log-Message "找到最近5分钟内的应用程序错误:"
                $events | ForEach-Object {
                    $eventTime = $_.TimeCreated.ToString('yyyy-MM-dd HH:mm:ss')
                    $eventMessage = $_.Message -replace "\r\n|\r|\n", " ".Substring(0, 200)
                    Add-Content -Path $logFile -Value "[$eventTime] $eventMessage"
                }
            } else {
                Log-Message "未找到最近的应用程序错误事件"
            }
        } catch {
            Log-Message "无法读取Windows事件日志: $_"
        }
    } else {
        Log-Message "成功! 应用程序在 $timeout 秒内未退出，可能正在正常运行。"
        Log-Message "请检查是否有应用程序窗口显示。"
        Log-Message "按Enter键继续并关闭应用程序..."
        Read-Host
        
        try {
            $process.Kill()
            Log-Message "已关闭应用程序进程"
        } catch {
            Log-Message "关闭应用程序时出错: $_"
        }
    }
    
    # 清理进程资源
    $process.Dispose()
} catch {
    Log-Message "启动应用程序时发生错误: $_"
}

Log-Message "\n调试完成，请查看日志文件: $logFile"
Log-Message "\n可能的解决方案:"
Log-Message "1. 检查Flutter SDK和Visual Studio是否正确安装"
Log-Message "2. 尝试使用 'flutter doctor' 检查环境问题"
Log-Message "3. 考虑在代码中添加更多日志输出以定位问题"