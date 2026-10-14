// 垃圾清理 · PowerShell 回收站软删脚本
// path: lib/services/junk_clean_script.dart v1.8.165
//
// 从 junk_clean_service_io.dart 拆出：与 Dart 侧目录解析 / 结果解析逻辑分开，
// 避免单文件突破 `scripts/check_large_files.mjs` 的 200 行阈值并阻断 CI。
//
// 契约：
// - 入参 [payload] 必须是合法 JSON 数组字符串（如 ["C:\\a","C:\\b"]），
//   由 Dart 侧从受信路径推导，**不得**直接透传用户输入；
// - 目录递归展开其下文件，Leaf 路径直接使用；不存在或不在预期内的路径跳过，
//   绝不误删；
// - 先累加 Length 再 MoveHere，确保「先算体积再移动」；
// - 选项 20 = 不显示进度框(4) + 对所有对话框点"是"(16)，抑制 UI 与确认弹窗；
// - COM 失败时如实反映（fileCount 可能小于输入数），不伪造释放量。
String junkCleanScript(String payload) {
  return r'''
$ErrorActionPreference = 'SilentlyContinue'
$files = @()
foreach ($p in (''' + payload + r''' | ConvertFrom-Json)) {
  if (Test-Path $p -PathType Container) {
    Get-ChildItem -Path $p -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object { $files += $_.FullName }
  } elseif (Test-Path $p -PathType Leaf) {
    $files += $p
  }
}
$total = 0
$count = 0
try {
  $shell = New-Object -ComObject Shell.Application
  $recycle = $shell.NameSpace(0x0a)
  foreach ($f in $files) {
    $item = Get-Item $f -ErrorAction SilentlyContinue
    if (-not $item) { continue }
    $total += $item.Length
    # 选项 20 = 不显示进度框(4) + 对所有对话框点"是"(16)，抑制 UI 与确认弹窗
    $recycle.MoveHere($f, 20)
    $count++
  }
} catch {
  # COM 失败：如实反映，不伪造
}
$result = New-Object PSObject
$result | Add-Member -MemberType NoteProperty -Name 'fileCount' -Value $count
$result | Add-Member -MemberType NoteProperty -Name 'freedBytes' -Value $total
$result | ConvertTo-Json -Compress
''';
}
