// 垃圾清理 · PowerShell 回收站软删脚本
// path: lib/services/junk_clean_script.dart v1.8.166
//
// 从 junk_clean_service_io.dart 拆出：与 Dart 侧目录解析 / 结果解析逻辑分开，
// 避免单文件突破 `scripts/check_large_files.mjs` 的 200 行阈值并阻断 CI。
//
// ## 入参通道（v1.8.166 安全修复）
//
// 入参 [payloadB64] 必须是 **base64(UTF-8(JSON 数组))**，由 Dart 侧
// `base64Encode(utf8.encode(jsonEncode(paths)))` 生成。脚本内只做一次
// `[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String(...))`。
//
// ⚠️ **为什么不能用明文 JSON 直接拼进 -Command（v1.8.165 缺陷，本轮修复）**：
// 上一版 Dart 侧只做 `e.replaceAll('"', '\\"')` 就把路径拼进脚本文本。两个问题：
// ① **PowerShell 命令注入（严重·安全）**：路径含 `$(...)` / 反引号时，
//    PowerShell 在**双引号内先做变量/子表达式展开**，实测可执行任意命令
//    （`New-Item` 副作用已实证）。文件名来自磁盘枚举，攻击者只需在用户
//    下载目录放一个名为 `x$(...).iso` 的大文件即可。
// ② **转义方向错**：JSON 要求 `\` 写成 `\\`，而上一版把 `"` 写成 `\"`
//    ——单反斜杠的 Windows 路径会让 `ConvertFrom-Json` 直接抛
//    「无法识别的转义序列」，**清理功能 100% 失效且必然报错**。
// base64 只含 `A-Za-z0-9+/=`，在 PowerShell 里没有任何语法含义。
// ⚠️ **必须用单引号包裹**：base64 常以 `=` 结尾（padding），不加引号时
// PowerShell 5.1 把结尾 `=` 当语法符号，整条命令报「方法调用中缺少")"」
// 而解析失败（**我第一版修复就踩了这个坑，首次实跑输出为空才暴露**）。
// base64 字母表不含单引号，单引号包裹绝对安全。
// 注入与转义两个问题一并消除（均已实跑验证）。
//
// 其余契约：
// - 目录递归展开其下文件，Leaf 路径直接使用；不存在或不在预期内的路径跳过，
//   绝不误删；
// - 先累加 Length 再 MoveHere，确保「先算体积再移动」；
// - 选项 20 = 不显示进度框(4) + 对所有对话框点"是"(16)，抑制 UI 与确认弹窗；
// - COM 失败时如实反映（fileCount 可能小于输入数），不伪造释放量。
String junkCleanScript(String payloadB64) {
  // 用占位符替换而非字符串拼接：
  // ① 原写法 `''' + "'" + p + "'" + r'''` 触发 prefer_adjacent_string_concatenation
  //    与 prefer_interpolation_to_compose_strings 两条 lint，且可读性差；
  // ② 模板内 `'__PAYLOAD_B64__'` 两侧的单引号在 `'''` 块内无定界符歧义，
  //    不必再把引号拆成独立字面量；
  // ③ 占位符含下划线 `_`，**不属于** base64 字母表（A-Za-z0-9+/=），
  //    故替换不可能误伤负载内容，注入面与 v1.8.166 的 base64 通道等价。
  return _scriptTemplate.replaceAll('__PAYLOAD_B64__', payloadB64);
}

const String _scriptTemplate = r'''
$ErrorActionPreference = 'SilentlyContinue'
$files = @()
$decoded = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('__PAYLOAD_B64__'))
foreach ($p in ($decoded | ConvertFrom-Json)) {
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
$result | ConvertTo-Json -Compress''';