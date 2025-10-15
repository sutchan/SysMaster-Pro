$releaseDir = 'e:\Dropbox\GitHub\SysMaster-Pro\build\windows\x64\runner\Release'
$dllsToCheck = @(
    'flutter_windows.dll',
    'screen_retriever_plugin.dll',
    'window_manager_plugin.dll',
    'kernel32.dll',
    'user32.dll',
    'ole32.dll',
    'shell32.dll',
    'comctl32.dll'
)

Write-Host "检查Release目录中的DLL文件..."
foreach ($dll in $dllsToCheck) {
    $localDllPath = Join-Path -Path $releaseDir -ChildPath $dll
    $systemDllPath = $null
    
    if ($dll -match '^[^_]+\.dll$' -and $dll -notin @('flutter_windows.dll', 'screen_retriever_plugin.dll', 'window_manager_plugin.dll')) {
        try {
            $systemDllPath = (Get-Command $dll -ErrorAction SilentlyContinue).Source
        } catch {}
    }
    
    if (Test-Path -Path $localDllPath) {
        $dllInfo = Get-Item $localDllPath
        Write-Host "✓ $dll 存在于Release目录中，大小: $($dllInfo.Length) 字节"
    } elseif ($systemDllPath) {
        Write-Host "✓ $dll 存在于系统中: $systemDllPath"
    } else {
        Write-Host "✗ 警告: 未找到 $dll"
    }
}

Write-Host "\n检查应用程序配置..."
# 检查主要的Flutter配置文件
$configFiles = @('flutter_assets/FontManifest.json', 'flutter_assets/NativeAssetsManifest.json')
foreach ($configFile in $configFiles) {
    $configPath = Join-Path -Path $releaseDir -ChildPath $configFile
    if (Test-Path -Path $configPath) {
        Write-Host "✓ 找到配置文件: $configFile"
    } else {
        Write-Host "✗ 警告: 未找到配置文件: $configFile"
    }
}

# 尝试用Process Monitor相关方法捕获更多信息
Write-Host "\n提示: 应用程序退出码-1073741819(0xC0000005)通常表示访问冲突。可能的原因包括："
Write-Host "1. DLL依赖问题"
Write-Host "2. 内存访问错误"
Write-Host "3. 代码中的空指针引用"
Write-Host "4. Flutter引擎初始化失败"
Write-Host "\n建议：考虑重新构建应用程序或检查项目的main.dart文件是否有问题。"