# 查找可能未被引用的Dart文件
$projectDir = Get-Location
$dartFiles = Get-ChildItem -Path $projectDir -Recurse -Include *.dart -File
$mainDart = Join-Path -Path $projectDir -ChildPath "lib\main.dart"

if (-not (Test-Path $mainDart)) {
    Write-Host "Error: main.dart not found!"
    exit 1
}

Write-Host "搜索未使用的Dart文件..."
Write-Host "总Dart文件数: $($dartFiles.Count)"

# 构建引用映射
$references = @{}
foreach ($file in $dartFiles) {
    $references[$file.FullName] = 0
}

# 搜索引用
foreach ($file in $dartFiles) {
    $content = Get-Content -Path $file.FullName -Raw
    
    foreach ($otherFile in $dartFiles) {
        if ($file.FullName -eq $otherFile.FullName) {
            continue
        }
        
        # 简化的引用检测 - 只检测文件名或路径片段
        $fileName = $otherFile.Name
        if ($content -match "$fileName" -and $content -match "import") {
            $references[$otherFile.FullName]++
        }
    }
}

# 查找未被引用的文件
$unusedFiles = @()
foreach ($file in $dartFiles) {
    # 排除main.dart和可能的测试文件
    if ($file.FullName -eq $mainDart -or $file.FullName -match "test") {
        continue
    }
    
    if ($references[$file.FullName] -eq 0) {
        $unusedFiles += $file
    }
}

Write-Host "\n可能未使用的文件:"
if ($unusedFiles.Count -eq 0) {
    Write-Host "未发现明显未使用的Dart文件"
} else {
    foreach ($file in $unusedFiles) {
        Write-Host "- $file"
    }
}

Write-Host "\n分析完成。"
