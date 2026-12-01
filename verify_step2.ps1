$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$exe = Join-Path $root 'KeyboardLock.exe'

Add-Type @'
using System;
using System.Runtime.InteropServices;
using System.Text;
public static class Step2Native
{
    private delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumChildWindows(IntPtr p, EnumProc cb, IntPtr l);
    [DllImport("user32.dll")] static extern int GetWindowText(IntPtr h, StringBuilder s, int c);
    [DllImport("user32.dll")] static extern bool PostMessage(IntPtr h, int m, IntPtr w, IntPtr l);
    [DllImport("user32.dll")] static extern void keybd_event(byte key, byte scan, uint flags, UIntPtr extra);
    [DllImport("user32.dll")] static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out Rect rect);
    public struct Rect { public int Left; public int Top; public int Right; public int Bottom; }
    private static string wanted;
    private static IntPtr found;
    private static bool partial;
    public static IntPtr Find(IntPtr parent, string text, bool contains=false) { wanted=text; partial=contains; found=IntPtr.Zero; EnumChildWindows(parent, Callback, IntPtr.Zero); return found; }
    static bool Callback(IntPtr h, IntPtr l) { var sb=new StringBuilder(256); GetWindowText(h,sb,sb.Capacity); string text=sb.ToString(); if((partial && text.Contains(wanted)) || (!partial && text==wanted)){found=h;return false;} return true; }
    public static string Text(IntPtr h) { var sb=new StringBuilder(256); GetWindowText(h,sb,sb.Capacity); return sb.ToString(); }
    public static void Click(IntPtr h) { PostMessage(h, 0x00F5, IntPtr.Zero, IntPtr.Zero); }
    public static void Tab() { keybd_event(0x09,0,0,UIntPtr.Zero); keybd_event(0x09,0,2,UIntPtr.Zero); }
    public static void Move(int x,int y) { SetCursorPos(x,y); }
    public static Rect GetRect(IntPtr h) { Rect r; GetWindowRect(h,out r); return r; }
}
'@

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
    [Step2Native]::Click([Step2Native]::Find($selector,'写作业模式'))
    $window=Wait-Window $process '写作业模式'
    $status=[Step2Native]::Find($window,'键盘：',$true)

    [Step2Native]::Move(10,400)
    Start-Sleep -Milliseconds 200
    $rect=[Step2Native]::GetRect($window)
    [Step2Native]::Move([int](($rect.Left+$rect.Right)/2),[int](($rect.Top+$rect.Bottom)/2))
    Start-Sleep -Milliseconds 1200
    if([Step2Native]::Text($status) -ne '键盘：已关闭') { throw 'Hover still changes keyboard state.' }

    [Step2Native]::Move(10,400)
    [Step2Native]::Tab()
    Start-Sleep -Milliseconds 300
    if([Step2Native]::Text($status) -ne '键盘：已开启') { throw 'Tab did not enable keyboard.' }

    [Step2Native]::Click([Step2Native]::Find($window,'退出'))
    if(-not $process.WaitForExit(5000)) { throw 'Mouse exit failed.' }
    Write-Output 'Hover disabled, Tab switching and mouse exit verified.'
}
finally {
    if(-not $process.HasExited) { $process.Kill(); $process.WaitForExit(5000) }
}
