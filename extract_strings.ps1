# 提取项目中需要翻译的字符串并生成.pot文件

# 设置输出文件路径
$potFilePath = "e:\Dropbox\GitHub\SysMaster-Pro\strings.pot"

# 获取当前日期时间
$now = Get-Date -Format "yyyy-MM-dd HH:mm:sszzz"

# 创建或清空输出文件
"# SOME DESCRIPTIVE TITLE." | Out-File -FilePath $potFilePath
"# Copyright (C) 2025 SysMaster Team" | Out-File -FilePath $potFilePath -Append
"# This file is distributed under the GNU General Public License Version 2 (GPL v2)." | Out-File -FilePath $potFilePath -Append
"# SysMaster Team <team@sysmaster.com>, 2025." | Out-File -FilePath $potFilePath -Append
"#" | Out-File -FilePath $potFilePath -Append
"#, fuzzy" | Out-File -FilePath $potFilePath -Append
"msgid \"\"" | Out-File -FilePath $potFilePath -Append
"msgstr \"\"" | Out-File -FilePath $potFilePath -Append
"" | Out-File -FilePath $potFilePath -Append

# 定义需要排除的文件类型
$excludedExtensions = @(".md", ".txt", ".ps1", ".json", ".manifest", ".gitignore", ".gitattributes")

# 定义需要排除的目录
$excludedDirectories = @("bin", "obj", ".git", "Data", "Tests", "Utils")

# 扫描所有.cs文件，排除指定的目录
$files = Get-ChildItem -Path "e:\Dropbox\GitHub\SysMaster-Pro" -Recurse -File | 
         Where-Object { 
             $_.Extension -eq ".cs" -and 
             (-not ($excludedDirectories | ForEach-Object { $_.FullName -like "*\$_\*" }))
         }

# 提取中文字符串的正则表达式模式
$stringPattern = '"([^"]*)"'  # 匹配双引号中的内容
$chineseCharPattern = '[\u4e00-\u9fa5]'  # 中文字符范围

# 用于存储已经提取过的字符串，避免重复
$extractedStrings = @()

# 遍历每个文件
foreach ($file in $files) {
    try {
        # 读取文件内容
        $content = Get-Content -Path $file.FullName -Encoding UTF8 -Raw
        
        # 使用正则表达式匹配所有字符串
        $matches = [regex]::Matches($content, $stringPattern)
        
        $lineNum = 1
        $lines = $content -split "`n"
        
        foreach ($match in $matches) {
            $string = $match.Groups[1].Value
            
            # 查找匹配的行号
            for ($i = 0; $i -lt $lines.Length; $i++) {
                if ($lines[$i] -match [regex]::Escape($match.Value)) {
                    $lineNum = $i + 1
                    break
                }
            }
            
            # 检查是否包含中文字符
            if ([regex]::IsMatch($string, $chineseCharPattern)) {
                # 检查是否已经提取过这个字符串
                if (-not $extractedStrings.Contains($string)) {
                    $extractedStrings += $string
                    
                    # 清理可能的特殊字符
                    $cleanString = $string.Replace('\n', '\\n').Replace('\t', '\\t').Replace('"', '\\"')
                    
                    # 添加到.pot文件
                    "#: $($file.Name):$lineNum" | Out-File -FilePath $potFilePath -Append -Encoding UTF8
                    "msgid \"$cleanString\"" | Out-File -FilePath $potFilePath -Append -Encoding UTF8
                    "msgstr \"\"" | Out-File -FilePath $potFilePath -Append -Encoding UTF8
                    "" | Out-File -FilePath $potFilePath -Append -Encoding UTF8
                }
            }
        }
    } catch {
        Write-Host "处理文件 $($file.FullName) 时出错: $_"
    }
}

Write-Host "字符串提取完成，已生成.pot文件: $potFilePath"
Write-Host "共提取了 $($extractedStrings.Count) 个需要翻译的中文字符串"