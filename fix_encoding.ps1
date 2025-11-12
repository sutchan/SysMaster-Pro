# PowerShell脚本用于修复Flutter项目中的文件编码和换行符问题
# 功能：移除BOM，将CRLF转换为LF，确保UTF-8编码

param(
    [string]$targetDirectory = ".\lib",
    [string[]]$fileExtensions = @(".dart")
)

Write-Host "开始修复文件编码和换行符问题..."
Write-Host "目标目录: $targetDirectory"
Write-Host "文件扩展名: $($fileExtensions -join ', ')`n"

# 获取所有符合条件的文件
$files = Get-ChildItem -Path $targetDirectory -Recurse -File |
    Where-Object { $fileExtensions -contains $_.Extension }

$totalFiles = $files.Count
$processedCount = 0
$bomRemovedCount = 0
$crlfToLfCount = 0
$errorCount = 0
$errorFiles = @()

Write-Host "找到 $totalFiles 个文件需要处理...`n"

foreach ($file in $files) {
    $processedCount++
    Write-Progress -Activity "处理文件" -Status "$processedCount/$totalFiles" -PercentComplete (($processedCount / $totalFiles) * 100)

    try {
        # 读取文件内容（使用字节数组以检测BOM）
        $bytes = [System.IO.File]::ReadAllBytes($file.FullName)
        $hasBom = $false
        $content = ""

        # 检测并移除UTF-8 BOM
        if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
            $hasBom = $true
            $content = [System.Text.Encoding]::UTF8.GetString($bytes, 3, $bytes.Length - 3)
            $bomRemovedCount++
        } else {
            # 尝试以UTF-8编码读取
            $content = [System.Text.Encoding]::UTF8.GetString($bytes)
        }

        # 检查换行符并转换
        $hasCrlf = $content.Contains("`r`n")
        if ($hasCrlf) {
            $content = $content.Replace("`r`n", "`n")
            $crlfToLfCount++
        }

        # 写回文件（无BOM的UTF-8）
        if ($hasBom -or $hasCrlf) {
            [System.IO.File]::WriteAllText($file.FullName, $content, [System.Text.UTF8Encoding]::new($false))
            $changes = @()
            if($hasBom) { $changes += "BOM Removed" }
            if($hasCrlf) { $changes += "CRLF->LF" }
            Write-Host "Fixed: $($file.FullName) - $($changes -join ', ')"
        }
    } catch {
        $errorCount++
        $errorFiles += $file.FullName
        Write-Host "处理失败: $($file.FullName) - $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Progress -Activity "处理文件" -Completed

Write-Host "`n处理完成!"
Write-Host "总计处理: $processedCount 个文件"
Write-Host "移除BOM: $bomRemovedCount 个文件"
Write-Host "转换换行符: $crlfToLfCount 个文件"
Write-Host "处理失败: $errorCount 个文件"

if ($errorCount -gt 0) {
    Write-Host "`n失败的文件列表:" -ForegroundColor Red
    $errorFiles | ForEach-Object { Write-Host "- $_" -ForegroundColor Red }
}

Write-Host "`n脚本执行完毕!"