<#
.SYNOPSIS
  G-5 屏内容冒烟（深链口径）：`--screen=<id>` 落在不同屏时，窗口像素必须真的不同。

.DESCRIPTION
  键盘注入在无人值守会话里送不进 iced 窗口（见 `smoke_screen_render.ps1` 的实测结论），
  但「不同屏渲染出不同内容」可以绕开输入注入来验证：用 `--screen=<id>` 逐屏启动，
  各抓一次窗口像素。任一屏空白、或两屏签名相同 ⇒ 真实缺陷（`--screen` 没生效 / 屏内容没差异）。

  仍然**不冒充**「内容正确」：这里证的是「不同屏 ⇒ 不同像素」，文案 / 布局正确性不做断言。

.PARAMETER ExePath
  待测 sm-ui.exe。

.PARAMETER Screens
  要逐屏比对的屏 id 列表，默认全部 10 屏（简单版 6 + 专家版 4）。

.PARAMETER TitlePattern
  主窗口标题片段。
#>
param(
    [Parameter(Mandatory = $true)][string]$ExePath,
    [string[]]$Screens = @(
        'dashboard', 'startup', 'settings', 'disk_cleanup', 'memory',
        'optimize', 'process', 'network', 'logs', 'maintenance'
    ),
    [string]$TitlePattern = 'SysMaster-Pro'
)

$ErrorActionPreference = 'Stop'
$exe = (Resolve-Path -LiteralPath $ExePath).Path

if (-not ('SmRender.Native' -as [type])) {
    Add-Type -Namespace SmRender -Name Native -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern System.IntPtr GetWindowDC(System.IntPtr hWnd);
[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern int ReleaseDC(System.IntPtr hWnd, System.IntPtr hDC);
[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern bool GetWindowRect(System.IntPtr hWnd, out RECT rect);
[System.Runtime.InteropServices.DllImport("gdi32.dll")] public static extern System.IntPtr CreateCompatibleDC(System.IntPtr hdc);
[System.Runtime.InteropServices.DllImport("gdi32.dll")] public static extern System.IntPtr CreateCompatibleBitmap(System.IntPtr hdc, int w, int h);
[System.Runtime.InteropServices.DllImport("gdi32.dll")] public static extern System.IntPtr SelectObject(System.IntPtr hdc, System.IntPtr obj);
[System.Runtime.InteropServices.DllImport("gdi32.dll")] public static extern bool BitBlt(System.IntPtr dst, int x, int y, int w, int h, System.IntPtr src, int sx, int sy, int rop);
[System.Runtime.InteropServices.DllImport("gdi32.dll")] public static extern int GetPixel(System.IntPtr hdc, int x, int y);
[System.Runtime.InteropServices.DllImport("gdi32.dll")] public static extern bool DeleteObject(System.IntPtr obj);
[System.Runtime.InteropServices.DllImport("gdi32.dll")] public static extern bool DeleteDC(System.IntPtr hdc);
[System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential)]
public struct RECT { public int Left; public int Top; public int Right; public int Bottom; }
'@
}

function Assert-True([bool]$cond, [string]$what) { if (-not $cond) { throw "断言失败：$what" } }

function Get-WindowSample([IntPtr]$hwnd, [string]$label) {
    $rect = New-Object SmRender.Native+RECT
    Assert-True ([SmRender.Native]::GetWindowRect($hwnd, [ref]$rect)) '取窗口矩形失败'
    $w = $rect.Right - $rect.Left
    $h = $rect.Bottom - $rect.Top
    Assert-True ($w -gt 200 -and $h -gt 100) "窗口尺寸异常：${w}x${h}"

    $src = [SmRender.Native]::GetWindowDC($hwnd)
    Assert-True ($src -ne [IntPtr]::Zero) '取窗口 DC 失败'
    $mem = [SmRender.Native]::CreateCompatibleDC($src)
    $bmp = [SmRender.Native]::CreateCompatibleBitmap($src, $w, $h)
    $old = [SmRender.Native]::SelectObject($mem, $bmp)
    try {
        Assert-True ([SmRender.Native]::BitBlt($mem, 0, 0, $w, $h, $src, 0, 0, 0x00CC0020)) 'BitBlt 抓取失败'
        $colors = @{}
        $total = 0
        $sig = New-Object System.Text.StringBuilder
        for ($y = 4; $y -lt $h - 4; $y += 8) {
            for ($x = 4; $x -lt $w - 4; $x += 8) {
                $c = [SmRender.Native]::GetPixel($mem, $x, $y)
                if ($c -eq -1) { continue }
                $colors[$c] = 1 + $colors[$c]
                [void]$sig.Append($c).Append('|')
                $total++
            }
        }
        Assert-True ($total -gt 0) '未采到任何像素'
        $dominant = ($colors.Values | Measure-Object -Maximum).Maximum
        return [pscustomobject]@{
            label     = $label
            size      = "${w}x${h}"
            distinct  = $colors.Count
            ratio     = [math]::Round($dominant / $total, 4)
            signature = $sig.ToString()
        }
    }
    finally {
        [void][SmRender.Native]::SelectObject($mem, $old)
        [void][SmRender.Native]::DeleteObject($bmp)
        [void][SmRender.Native]::DeleteDC($mem)
        [void][SmRender.Native]::ReleaseDC($hwnd, $src)
    }
}

# 启动一次并抓图；建窗后立刻关掉，避免下一次启动抢单实例锁。
function Get-ScreenShot([string]$screenId) {
    $proc = $null
    try {
        $proc = Start-Process -FilePath $exe -ArgumentList "--screen=$screenId" -PassThru
        $deadline = (Get-Date).AddSeconds(30)
        while ((Get-Date) -lt $deadline) {
            $proc.Refresh()
            Assert-True (-not $proc.HasExited) "--screen=$screenId 启动后提前退出（exit $($proc.ExitCode)）"
            if ($proc.MainWindowTitle -match $TitlePattern) { break }
            Start-Sleep -Milliseconds 250
        }
        Assert-True ($proc.MainWindowTitle -match $TitlePattern) "--screen=$screenId 30 秒内未建成主窗口"
        Start-Sleep -Milliseconds 900
        $hwnd = $proc.MainWindowHandle
        Assert-True ($hwnd -ne [IntPtr]::Zero) '拿不到主窗口句柄'
        $sample = Get-WindowSample $hwnd "--screen=$screenId"
        Assert-True ($sample.distinct -ge 4) "$($sample.label)：画面仅 $($sample.distinct) 种颜色（疑似空白 / 未渲染）"
        return $sample
    }
    finally {
        if ($null -ne $proc -and -not $proc.HasExited) {
            $null = $proc.CloseMainWindow()
            Start-Sleep -Seconds 2
            if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force }
        }
    }
}

$samples = @()
foreach ($id in $Screens) {
    $s = Get-ScreenShot $id
    Write-Output "PASS: --screen=$id 非空白（$($s.size)，$($s.distinct) 色，主色占比 $($s.ratio)）"
    $samples += $s
}

# 逐对比签名：任意两屏像素完全相同 ⇒ --screen 未生效或两屏渲染同一内容。
for ($i = 0; $i -lt $samples.Count; $i++) {
    for ($j = $i + 1; $j -lt $samples.Count; $j++) {
        Assert-True ($samples[$i].signature -ne $samples[$j].signature) `
            "$($samples[$i].label) 与 $($samples[$j].label) 像素完全相同——--screen 未生效或两屏渲染同一内容"
    }
}

$summary = ($samples | ForEach-Object { "$($_.label)=$($_.distinct) 色" }) -join ' / '
Write-Output "PASS: 屏内容冒烟（$($samples.Count) 屏互不相同：$summary）"
