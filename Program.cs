using System;
using System.Drawing;
using System.Runtime.InteropServices;
using System.Windows.Forms;

internal static class Program
{
    [STAThread]
    private static void Main()
    {
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);

        using (ModeSelectionForm selector = new ModeSelectionForm())
        {
            Application.Run(selector);
            if (selector.SelectedMode == AppMode.None)
            {
                return;
            }

            using (KeyboardHookForm form = CreateForm(selector.SelectedMode))
            {
                Application.Run(form);
            }
        }
    }

    private static KeyboardHookForm CreateForm(AppMode mode)
    {
        if (mode == AppMode.Cleaning)
        {
            return new CleaningForm();
        }

        return new HomeworkForm();
    }
}

internal enum AppMode
{
    None,
    Cleaning,
    Homework
}

internal static class NativeMethods
{
    public const int WH_KEYBOARD_LL = 13;
    public const int WM_KEYDOWN = 0x0100;
    public const int WM_KEYUP = 0x0101;
    public const int WM_SYSKEYDOWN = 0x0104;
    public const int WM_SYSKEYUP = 0x0105;
    public const int VK_TAB = 0x09;

    public delegate IntPtr LowLevelKeyboardProc(int code, IntPtr wParam, IntPtr lParam);

    [DllImport("user32.dll", CharSet = CharSet.Auto, SetLastError = true)]
    public static extern IntPtr SetWindowsHookEx(int hookId, LowLevelKeyboardProc callback, IntPtr moduleHandle, uint threadId);

    [DllImport("user32.dll", CharSet = CharSet.Auto, SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    public static extern bool UnhookWindowsHookEx(IntPtr hookHandle);

    [DllImport("user32.dll", CharSet = CharSet.Auto, SetLastError = true)]
    public static extern IntPtr CallNextHookEx(IntPtr hookHandle, int code, IntPtr wParam, IntPtr lParam);

    [DllImport("kernel32.dll", CharSet = CharSet.Auto, SetLastError = true)]
    public static extern IntPtr GetModuleHandle(string moduleName);
}

internal abstract class KeyboardHookForm : Form
{
    private readonly NativeMethods.LowLevelKeyboardProc keyboardProc;
    private IntPtr keyboardHook;

    protected KeyboardHookForm()
    {
        keyboardProc = new NativeMethods.LowLevelKeyboardProc(KeyboardHookProc);
    }

    protected void InstallKeyboardHook()
    {
        keyboardHook = NativeMethods.SetWindowsHookEx(
            NativeMethods.WH_KEYBOARD_LL,
            keyboardProc,
            NativeMethods.GetModuleHandle(null),
            0);

        if (keyboardHook == IntPtr.Zero)
        {
            throw new InvalidOperationException("Keyboard hook failed. Error=" + Marshal.GetLastWin32Error());
        }
    }

    protected void RemoveKeyboardHook()
    {
        if (keyboardHook != IntPtr.Zero)
        {
            NativeMethods.UnhookWindowsHookEx(keyboardHook);
            keyboardHook = IntPtr.Zero;
        }
    }

    protected abstract IntPtr HandleKeyboardMessage(int code, IntPtr wParam, IntPtr lParam);

    protected override void Dispose(bool disposing)
    {
        if (disposing)
        {
            RemoveKeyboardHook();
        }

        base.Dispose(disposing);
    }

    private IntPtr KeyboardHookProc(int code, IntPtr wParam, IntPtr lParam)
    {
        if (code >= 0)
        {
            return HandleKeyboardMessage(code, wParam, lParam);
        }

        return NativeMethods.CallNextHookEx(keyboardHook, code, wParam, lParam);
    }
}

internal sealed class ModeSelectionForm : Form
{
    public AppMode SelectedMode { get; private set; }

    public ModeSelectionForm()
    {
        Text = "键盘锁 - 选择模式";
        FormBorderStyle = FormBorderStyle.FixedDialog;
        StartPosition = FormStartPosition.CenterScreen;
        MaximizeBox = false;
        MinimizeBox = false;
        ClientSize = new Size(340, 190);

        Button cleaningButton = new Button();
        cleaningButton.Text = "全屏清洁模式";
        cleaningButton.Size = new Size(220, 50);
        cleaningButton.Location = new Point(60, 35);
        cleaningButton.Click += delegate { SelectedMode = AppMode.Cleaning; Close(); };
        Controls.Add(cleaningButton);

        Button homeworkButton = new Button();
        homeworkButton.Text = "写作业模式";
        homeworkButton.Size = new Size(220, 50);
        homeworkButton.Location = new Point(60, 105);
        homeworkButton.Click += delegate { SelectedMode = AppMode.Homework; Close(); };
        Controls.Add(homeworkButton);
    }
}

internal sealed class CleaningForm : KeyboardHookForm
{
    private readonly Label titleLabel;
    private readonly Label instructionLabel;
    private readonly Button exitButton;
    private bool closing;

    public CleaningForm()
    {
        Text = "键盘锁";
        FormBorderStyle = FormBorderStyle.None;
        StartPosition = FormStartPosition.Manual;
        Bounds = SystemInformation.VirtualScreen;
        TopMost = true;
        ShowInTaskbar = true;
        BackColor = Color.FromArgb(17, 24, 39);
        DoubleBuffered = true;

        titleLabel = new Label();
        titleLabel.Text = "键盘清洁模式";
        titleLabel.Font = new Font("Microsoft YaHei UI", 28F, FontStyle.Bold);
        titleLabel.ForeColor = Color.White;
        titleLabel.AutoSize = true;
        titleLabel.TextAlign = ContentAlignment.MiddleCenter;
        Controls.Add(titleLabel);

        instructionLabel = new Label();
        instructionLabel.Text = "键盘输入已拦截。清洁结束后，请用鼠标点击按钮退出。";
        instructionLabel.Font = new Font("Microsoft YaHei UI", 14F);
        instructionLabel.ForeColor = Color.FromArgb(209, 213, 219);
        instructionLabel.AutoSize = true;
        Controls.Add(instructionLabel);

        exitButton = new Button();
        exitButton.Text = "结束清洁";
        exitButton.Font = new Font("Microsoft YaHei UI", 16F, FontStyle.Bold);
        exitButton.Size = new Size(220, 64);
        exitButton.BackColor = Color.FromArgb(37, 99, 235);
        exitButton.ForeColor = Color.White;
        exitButton.FlatStyle = FlatStyle.Flat;
        exitButton.FlatAppearance.BorderSize = 0;
        exitButton.Click += delegate { ExitMode(); };
        Controls.Add(exitButton);

        Layout += CleaningFormLayout;
        Load += CleaningFormLoad;
        FormClosed += CleaningFormFormClosed;
    }

    protected override IntPtr HandleKeyboardMessage(int code, IntPtr wParam, IntPtr lParam)
    {
        return (IntPtr)1;
    }

    private void CleaningFormLoad(object sender, EventArgs e)
    {
        try
        {
            InstallKeyboardHook();
        }
        catch (Exception ex)
        {
            MessageBox.Show("无法启动键盘拦截，程序将退出。" + ex.Message,
                "键盘锁", MessageBoxButtons.OK, MessageBoxIcon.Error);
            Close();
        }
    }

    private void CleaningFormFormClosed(object sender, FormClosedEventArgs e)
    {
        RemoveKeyboardHook();
    }

    private void CleaningFormLayout(object sender, LayoutEventArgs e)
    {
        int centerX = Width / 2;
        int centerY = Height / 2;

        titleLabel.Location = new Point(centerX - titleLabel.Width / 2, centerY - 100);
        instructionLabel.Location = new Point(centerX - instructionLabel.Width / 2, centerY - 30);
        exitButton.Location = new Point(centerX - exitButton.Width / 2, centerY + 60);
    }

    private void ExitMode()
    {
        if (!closing)
        {
            closing = true;
            Close();
        }
    }
}

internal sealed class HomeworkForm : KeyboardHookForm
{
    private readonly HomeworkState homeworkState = new HomeworkState();
    private readonly Label statusLabel;
    private readonly Label hintLabel;
    private readonly Button toggleButton;
    private readonly Button exitButton;
    private bool tabDown;
    private bool closing;

    public HomeworkForm()
    {
        Text = "写作业模式";
        FormBorderStyle = FormBorderStyle.FixedToolWindow;
        StartPosition = FormStartPosition.Manual;
        Size = new Size(360, 190);
        TopMost = true;
        ShowInTaskbar = true;
        BackColor = Color.FromArgb(17, 24, 39);

        Rectangle workArea = Screen.PrimaryScreen.WorkingArea;
        Location = new Point(workArea.Right - Width - 20, workArea.Top + 20);

        statusLabel = new Label();
        statusLabel.Font = new Font("Microsoft YaHei UI", 16F, FontStyle.Bold);
        statusLabel.ForeColor = Color.White;
        statusLabel.AutoSize = true;
        statusLabel.Location = new Point(24, 20);
        Controls.Add(statusLabel);

        hintLabel = new Label();
        hintLabel.Font = new Font("Microsoft YaHei UI", 10F);
        hintLabel.ForeColor = Color.FromArgb(209, 213, 219);
        hintLabel.AutoSize = true;
        hintLabel.Location = new Point(24, 62);
        Controls.Add(hintLabel);

        toggleButton = new Button();
        toggleButton.Size = new Size(130, 42);
        toggleButton.Location = new Point(24, 100);
        toggleButton.Font = new Font("Microsoft YaHei UI", 11F, FontStyle.Bold);
        toggleButton.BackColor = Color.FromArgb(37, 99, 235);
        toggleButton.ForeColor = Color.White;
        toggleButton.FlatStyle = FlatStyle.Flat;
        toggleButton.FlatAppearance.BorderSize = 0;
        toggleButton.FlatAppearance.MouseOverBackColor = Color.FromArgb(59, 130, 246);
        toggleButton.Click += ToggleButtonClick;
        Controls.Add(toggleButton);

        exitButton = new Button();
        exitButton.Text = "退出";
        exitButton.Size = new Size(130, 42);
        exitButton.Location = new Point(180, 100);
        exitButton.Font = new Font("Microsoft YaHei UI", 11F, FontStyle.Bold);
        exitButton.BackColor = Color.FromArgb(243, 244, 246);
        exitButton.ForeColor = Color.FromArgb(17, 24, 39);
        exitButton.FlatStyle = FlatStyle.Flat;
        exitButton.FlatAppearance.BorderSize = 0;
        exitButton.FlatAppearance.MouseOverBackColor = Color.FromArgb(229, 231, 235);
        exitButton.Click += delegate { ExitMode(); };
        Controls.Add(exitButton);

        Load += HomeworkFormLoad;
        FormClosed += HomeworkFormFormClosed;
        UpdateDisplay();
    }

    protected override IntPtr HandleKeyboardMessage(int code, IntPtr wParam, IntPtr lParam)
    {
        int message = wParam.ToInt32();
        int virtualKey = Marshal.ReadInt32(lParam);

        if (message == NativeMethods.WM_KEYDOWN || message == NativeMethods.WM_SYSKEYDOWN)
        {
            if (virtualKey == NativeMethods.VK_TAB)
            {
                if (!tabDown)
                {
                    homeworkState.ToggleKeyboard();
                    tabDown = true;
                    UpdateDisplay();
                }

                return (IntPtr)1;
            }

            return GetRoutingResult(virtualKey, code, wParam, lParam);
        }

        if (message == NativeMethods.WM_KEYUP || message == NativeMethods.WM_SYSKEYUP)
        {
            if (virtualKey == NativeMethods.VK_TAB)
            {
                tabDown = false;
                return (IntPtr)1;
            }

            return GetRoutingResult(virtualKey, code, wParam, lParam);
        }

        return NativeMethods.CallNextHookEx(IntPtr.Zero, code, wParam, lParam);
    }

    private void HomeworkFormLoad(object sender, EventArgs e)
    {
        try
        {
            InstallKeyboardHook();
        }
        catch (Exception ex)
        {
            MessageBox.Show("无法启动键盘拦截，程序将退出。" + ex.Message,
                "写作业模式", MessageBoxButtons.OK, MessageBoxIcon.Error);
            Close();
        }
    }

    private void HomeworkFormFormClosed(object sender, FormClosedEventArgs e)
    {
        RemoveKeyboardHook();
    }

    private void ToggleButtonClick(object sender, EventArgs e)
    {
        homeworkState.ToggleKeyboard();
        UpdateDisplay();
    }

    private IntPtr GetRoutingResult(int virtualKey, int code, IntPtr wParam, IntPtr lParam)
    {
        if (homeworkState.ShouldBlockKey(virtualKey))
        {
            return (IntPtr)1;
        }

        return NativeMethods.CallNextHookEx(IntPtr.Zero, code, wParam, lParam);
    }

    private void UpdateDisplay()
    {
        bool blocked = homeworkState.KeyboardBlocked;
        statusLabel.Text = blocked ? "键盘：已关闭" : "键盘：已开启";
        toggleButton.Text = blocked ? "开启键盘" : "关闭键盘";

        hintLabel.Text = "Tab 切换键盘；鼠标点击退出";
    }

    private void ExitMode()
    {
        if (!closing)
        {
            closing = true;
            Close();
        }
    }
}
