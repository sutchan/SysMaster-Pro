// 自启动项采集 · PowerShell 枚举脚本（四类来源）
// path: lib/services/startup_service_script.dart v1.8.165
//
// 从 startup_service_io.dart 拆出：该脚本常量占约 88 行，与 Dart 侧解析逻辑
// 混在同一文件会使文件突破 `scripts/check_large_files.mjs` 的 200 行阈值并
// 阻断 CI。按「常量/工具分别成文件」原则单独承载。
//
// 输出约定：JSON 数组，每项含 name / publisher / path / type / impact / enabled；
// 末尾 `ConvertTo-Json -Compress` 压成一行，由 Dart 侧 `jsonDecode` 解析，
// 规避路径中的分隔符冲突。
//
// 采集范围（与「启动项管理」页三类 Tab 对齐）：
// 1) 注册表 Run / RunOnce（HKCU / HKLM + Wow6432Node）
// 2) 启动文件夹（当前用户 + 公共）
// 3) 系统服务（Automatic 启动）
// 4) 计划任务（Logon 触发且未禁用）
const String kStartupEnumerationScript = r'''
$ErrorActionPreference = 'SilentlyContinue'
$arr = @()

function AddItem($name, $publisher, $path, $type, $impact, $enabled) {
  if (-not $name) { return }
  $o = New-Object PSObject
  $o | Add-Member -MemberType NoteProperty -Name 'name' -Value ([string]$name)
  $o | Add-Member -MemberType NoteProperty -Name 'publisher' -Value ([string]($publisher))
  $o | Add-Member -MemberType NoteProperty -Name 'path' -Value ([string]($path))
  $o | Add-Member -MemberType NoteProperty -Name 'type' -Value ([string]($type))
  $o | Add-Member -MemberType NoteProperty -Name 'impact' -Value ([string]($impact))
  $o | Add-Member -MemberType NoteProperty -Name 'enabled' -Value ([bool]($enabled))
  $arr += $o
}

# 1) 注册表 Run / RunOnce（HKCU / HKLM + Wow6432Node）
$regPaths = @(
  'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run',
  'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run',
  'HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce',
  'HKLM:\Software\Microsoft\Windows\CurrentVersion\RunOnce',
  'HKCU:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Run',
  'HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Run'
)
foreach ($rp in $regPaths) {
  if (Test-Path $rp) {
    $props = Get-ItemProperty -Path $rp
    $props.PSObject.Properties |
      Where-Object { $_.Name -notmatch '^PSPath|^PSParentPath|^PSChildName|^PSDrive|^PSProvider|^PSIsContainer' } |
      ForEach-Object {
        $cmd = $_.Value
        $exe = $null
        if ($cmd) {
          $t = ([string]$cmd).Trim()
          if ($t.StartsWith('"')) {
            $m = [regex]::Match($t, '^"([^"]+)"')
            if ($m.Success) { $exe = $m.Groups[1].Value }
          } else {
            $exe = ($t -split '\s+')[0]
          }
        }
        $pub = '未知发布者'
        if ($exe -and (Test-Path $exe)) {
          try {
            $pub = (Get-Item $exe).VersionInfo.CompanyName
            if (-not $pub) { $pub = '未知发布者' }
          } catch { }
        }
        AddItem -name $_.Name -publisher $pub -path $exe -type '注册表启动项' -impact '中' -enabled $true
      }
  }
}

# 2) 启动文件夹（当前用户 + 公共）
$startupDirs = @(
  "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup",
  "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Startup"
)
foreach ($d in $startupDirs) {
  if (Test-Path $d) {
    Get-ChildItem $d | ForEach-Object {
      $lnk = $_.FullName
      $target = ''
      try {
        $sh = New-Object -ComObject WScript.Shell
        $target = $sh.CreateShortcut($lnk).TargetPath
      } catch { }
      AddItem -name $_.BaseName -publisher '未知发布者' -path $target -type '启动文件夹' -impact '低' -enabled $true
    }
  }
}

# 3) 系统服务（Automatic 启动）
Get-Service | Where-Object { $_.StartType -eq 'Automatic' } | ForEach-Object {
  AddItem -name $_.DisplayName -publisher 'Microsoft Windows' -path $_.Name -type 'Windows 服务' -impact '高' -enabled ($_.Status -eq 'Running')
}

# 4) 计划任务（Logon 触发且未禁用）
Get-ScheduledTask | Where-Object {
  $_.State -ne 'Disabled' -and ($_.Triggers | Where-Object { $_.CimClass.CimClassName -like '*Logon*' })
} | ForEach-Object {
  AddItem -name $_.TaskName -publisher '未知发布者' -path '' -type '计划任务' -impact '中' -enabled ($_.State -ne 'Disabled')
}

$arr | ConvertTo-Json -Compress
''';
