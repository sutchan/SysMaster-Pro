# 脚本用于将lib目录下的所有Dart文件转换为UTF-8无BOM格式，并统一换行符为Unix LF

$libDir = "e:\Dropbox\GitHub\SysMaster-Pro\lib"
$files = Get-ChildItem -Path $libDir -Recurse -Filter *.dart

Write-Host "开始处理 $($files.Count) 个Dart文件..."

foreach ($file in $files) {
    try {
        # 读取文件内容
        $content = Get-Content -Path $file.FullName -Raw
        
        # 替换Windows换行符为Unix换行符
        $content = $content -replace "`r`n", "`n"
        
        # 写入为UTF-8无BOM
        [System.IO.File]::WriteAllText($file.FullName, $content, [System.Text.Encoding]::UTF8)
        
        Write-Host "已处理: $($file.FullName)"
    } catch {
        Write-Host "处理文件 $($file.FullName) 时出错: $_"
    }
}

Write-Host "所有文件处理完成！"