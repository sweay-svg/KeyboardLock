$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$exe = Join-Path $root 'KeyboardLock.exe'

Add-Type @'
using System;
using System.Runtime.InteropServices;
using System.Text;
public static class Step1Native
{
    private delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumChildWindows(IntPtr p, EnumProc cb, IntPtr l);
    [DllImport("user32.dll")] static extern int GetWindowText(IntPtr h, StringBuilder s, int c);
    [DllImport("user32.dll")] static extern bool PostMessage(IntPtr h, int m, IntPtr w, IntPtr l);
    [DllImport("user32.dll")] static extern void keybd_event(byte key, byte scan, uint flags, UIntPtr extra);
    private static string wanted;
    private static IntPtr found;
    public static IntPtr Find(IntPtr parent, string text) { wanted=text; found=IntPtr.Zero; EnumChildWindows(parent, Callback, IntPtr.Zero); return found; }
    static bool Callback(IntPtr h, IntPtr l) { var sb=new StringBuilder(256); GetWindowText(h,sb,sb.Capacity); if(sb.ToString()==wanted){found=h;return false;} return true; }
    public static void Click(IntPtr h) { PostMessage(h, 0x00F5, IntPtr.Zero, IntPtr.Zero); }
    public static void EscDown() { keybd_event(0x1B,0,0,UIntPtr.Zero); }
    public static void EscUp() { keybd_event(0x1B,0,2,UIntPtr.Zero); }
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

function Test-Mode($choiceText, $windowTitle, $exitText) {
    $process=Start-Process -FilePath $exe -PassThru
    try {
        $selector=Wait-Window $process '键盘锁 - 选择模式'
        [Step1Native]::Click([Step1Native]::Find($selector,$choiceText))
        $window=Wait-Window $process $windowTitle
        [Step1Native]::EscDown()
        Start-Sleep -Milliseconds 3500
        [Step1Native]::EscUp()
        if($process.HasExited) { throw "$windowTitle still exits on Esc." }
        [Step1Native]::Click([Step1Native]::Find($window,$exitText))
        if(-not $process.WaitForExit(5000)) { throw "$windowTitle mouse exit failed." }
        Write-Output "$windowTitle verified."
    }
    finally {
        [Step1Native]::EscUp()
        if(-not $process.HasExited) { $process.Kill(); $process.WaitForExit(5000) }
    }
}

Test-Mode '全屏清洁模式' '键盘锁' '结束清洁'
Test-Mode '写作业模式' '写作业模式' '退出'
