# 临时脚本：安全同步 docs/ 下文档头部版本元信息至 1.8.11（2026-08-20）
# 严格使用 UTF8 编码读写，避免 GBK 误转码损坏中文。
$root = "e:/Github/SysMaster-Pro/docs"
$newVer = "1.8.11"
$newDate = "2026-08-20"
$files = Get-ChildItem -Path $root -Recurse -Filter *.md

foreach ($f in $files) {
    $lines = Get-Content -Path $f.FullName -Encoding UTF8
    $changed = $false
    $maxLine = [Math]::Min(8, $lines.Count)
    for ($i = 0; $i -lt $maxLine; $i++) {
        $line = $lines[$i]
        # 版本行：文档版本 / 对应应用版本 / 文件版本，值为 1.8.0 / 1.7.2 / 1.7.0
        if ($line -match '\*\*(文档版本|对应应用版本|文件版本)\*\*\s*:\s*1\.(8\.0|7\.2|7\.0)') {
            $lines[$i] = $line -replace '1\.(8\.0|7\.2|7\.0)', $newVer
            $changed = $true
            continue
        }
        # 更新日期行
        if ($line -match '\*\*更新日期\*\*:\s*\d{4}-\d{2}-\d{2}') {
            $lines[$i] = $line -replace '\d{4}-\d{2}-\d{2}.*$', $newDate
            $changed = $true
            continue
        }
    }
    if ($changed) {
        Set-Content -Path $f.FullName -Value $lines -Encoding UTF8
        Write-Host "updated: $($f.FullName)"
    }
}
Write-Host "DONE"
