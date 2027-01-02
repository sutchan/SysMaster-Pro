<#
.SYNOPSIS
  G-5 屏渲染冒烟：主窗口必须真的画出内容（不是空白 / 纯色 / 黑窗），且逐屏切换后仍非空白。

.DESCRIPTION
  用 GetWindowDC + BitBlt 抓窗口像素（不依赖桌面合成、窗口被遮挡也有效），
  对采样点统计「不同颜色数」与「主色占比」。断言口径写死为**非空白**：
  颜色数 ≥ 4 且主色占比 ≤ 0.98。**不冒充**「内容正确」——文案 / 布局正确性仍需人工或 E2E。

.PARAMETER ExePath
  待测 sm-ui.exe。

.PARAMETER Steps
  切屏次数（默认 3，覆盖概览之外的若干屏）。
#>
param(
    [Parameter(Mandatory = $true)][string]$ExePath,
    [int]$Steps = 3,
    # 主窗口标题片段（默认产品标题；本地校准抓图机制时可指向任意应用）。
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
[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern bool PostMessage(System.IntPtr hWnd, uint msg, System.IntPtr wParam, System.IntPtr lParam);
[System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential)]
public struct RECT { public int Left; public int Top; public int Right; public int Bottom; }
'@
}

$WM_KEYDOWN = 0x0100
$WM_KEYUP = 0x0101
$VK_CONTROL = 0x11
$VK_TAB = 0x09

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
        for ($y = 4; $y -lt $h - 4; $y += 8) {
            for ($x = 4; $x -lt $w - 4; $x += 8) {
                $c = [SmRender.Native]::GetPixel($mem, $x, $y)
                if ($c -eq -1) { continue }
                $colors[$c] = 1 + $colors[$c]
                $total++
            }
        }
        Assert-True ($total -gt 0) '未采到任何像素'
        $dominant = ($colors.Values | Measure-Object -Maximum).Maximum
        return [pscustomobject]@{
            label    = $label
            size     = "${w}x${h}"
            sampled  = $total
            distinct = $colors.Count
            ratio    = [math]::Round($dominant / $total, 4)
        }
    }
    finally {
        [void][SmRender.Native]::SelectObject($mem, $old)
        [void][SmRender.Native]::DeleteObject($bmp)
        [void][SmRender.Native]::DeleteDC($mem)
        [void][SmRender.Native]::ReleaseDC($hwnd, $src)
    }
}

function Assert-NotBlank($sample) {
    Assert-True ($sample.distinct -ge 4) "$($sample.label)：画面仅 $($sample.distinct) 种颜色（疑似空白 / 未渲染）"
    Assert-True ($sample.ratio -le 0.98) "$($sample.label)：主色占比 $($sample.ratio) 过高（疑似纯色空窗）"
    Write-Output "PASS: $($sample.label) 非空白（$($sample.size)，采样 $($sample.sampled) 点，$($sample.distinct) 色，主色占比 $($sample.ratio)）"
}

$proc = $null
try {
    $proc = Start-Process -FilePath $exe -PassThru
    $deadline = (Get-Date).AddSeconds(30)
    while ((Get-Date) -lt $deadline) {
        $proc.Refresh()
        Assert-True (-not $proc.HasExited) "sm-ui 提前退出（exit $($proc.ExitCode)）"
        if ($proc.MainWindowTitle -match $TitlePattern) { break }
        Start-Sleep -Milliseconds 250
    }
    Assert-True ($proc.MainWindowTitle -match $TitlePattern) '30 秒内未建成主窗口'
    Start-Sleep -Milliseconds 800

    $hwnd = $proc.MainWindowHandle
    Assert-True ($hwnd -ne [IntPtr]::Zero) '拿不到主窗口句柄'
    Assert-NotBlank (Get-WindowSample $hwnd '概览屏')

    [void][SmRender.Native]::PostMessage($hwnd, $WM_KEYDOWN, [IntPtr]$VK_CONTROL, [IntPtr]::Zero)
    try {
        for ($i = 1; $i -le $Steps; $i++) {
            [void][SmRender.Native]::PostMessage($hwnd, $WM_KEYDOWN, [IntPtr]$VK_TAB, [IntPtr]::Zero)
            [void][SmRender.Native]::PostMessage($hwnd, $WM_KEYUP, [IntPtr]$VK_TAB, [IntPtr]::Zero)
            Start-Sleep -Milliseconds 700
            $proc.Refresh()
            Assert-True (-not $proc.HasExited) "切屏第 $i 步后进程退出（exit $($proc.ExitCode)）"
            Assert-NotBlank (Get-WindowSample $hwnd "第 $i 次切屏后")
        }
    }
    finally {
        [void][SmRender.Native]::PostMessage($hwnd, $WM_KEYUP, [IntPtr]$VK_CONTROL, [IntPtr]::Zero)
    }
    Write-Output "PASS: 屏渲染冒烟（$($Steps + 1) 次抓图全部非空白）"
}
finally {
    if ($null -ne $proc -and -not $proc.HasExited) {
        $null = $proc.CloseMainWindow()
        Start-Sleep -Seconds 2
        if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force }
    }
}
