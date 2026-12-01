$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$exe = Join-Path $root 'KeyboardLock.exe'
$image = Join-Path $root '写作业模式按钮预览.png'

Add-Type -AssemblyName System.Drawing
Add-Type @'
using System;
using System.Runtime.InteropServices;
using System.Text;
public static class CaptureNative
{
    private delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumChildWindows(IntPtr p, EnumProc cb, IntPtr l);
    [DllImport("user32.dll")] static extern int GetWindowText(IntPtr h, StringBuilder s, int c);
    [DllImport("user32.dll")] static extern bool PostMessage(IntPtr h, int m, IntPtr w, IntPtr l);
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out Rect rect);
    [DllImport("user32.dll")] static extern bool SetProcessDpiAwarenessContext(IntPtr context);
    public struct Rect { public int Left; public int Top; public int Right; public int Bottom; }
    private static string wanted;
    private static IntPtr found;
    public static void MakeDpiAware() { SetProcessDpiAwarenessContext(new IntPtr(-4)); }
    public static IntPtr Find(IntPtr parent, string text) { wanted=text; found=IntPtr.Zero; EnumChildWindows(parent, Callback, IntPtr.Zero); return found; }
    static bool Callback(IntPtr h, IntPtr l) { var sb=new StringBuilder(256); GetWindowText(h,sb,sb.Capacity); if(sb.ToString()==wanted){found=h;return false;} return true; }
    public static void Click(IntPtr h) { PostMessage(h, 0x00F5, IntPtr.Zero, IntPtr.Zero); }
    public static Rect GetRect(IntPtr h) { Rect r; GetWindowRect(h,out r); return r; }
}
'@

[CaptureNative]::MakeDpiAware()

function Wait-Window($process, $title) {
    $deadline=(Get-Date).AddSeconds(10)
    while(-not $process.HasExited) {
        $process.Refresh()
        if($process.MainWindowTitle -eq $title) { return $process.MainWindowHandle }
        if((Get-Date) -gt $deadline) { throw "Window not found: $title" }
        Start-Sleep -Milliseconds 100
    }
    throw 'Process exited early.'
}

$process=Start-Process -FilePath $exe -PassThru
try {
    $selector=Wait-Window $process '键盘锁 - 选择模式'
    [CaptureNative]::Click([CaptureNative]::Find($selector,'写作业模式'))
    $window=Wait-Window $process '写作业模式'
    Start-Sleep -Milliseconds 500
    $rect=[CaptureNative]::GetRect($window)
    $width=$rect.Right-$rect.Left
    $height=$rect.Bottom-$rect.Top
    $bitmap=New-Object System.Drawing.Bitmap($width,$height)
    $graphics=[System.Drawing.Graphics]::FromImage($bitmap)
    try {
        $graphics.CopyFromScreen($rect.Left,$rect.Top,0,0,$bitmap.Size)
        $bitmap.Save($image,[System.Drawing.Imaging.ImageFormat]::Png)
    }
    finally {
        $graphics.Dispose()
        $bitmap.Dispose()
    }
    [CaptureNative]::Click([CaptureNative]::Find($window,'退出'))
    [void]$process.WaitForExit(5000)
    Write-Output $image
}
finally {
    if(-not $process.HasExited) { $process.Kill(); $process.WaitForExit(5000) }
}
