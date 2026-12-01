using System;

public static class HomeworkStateTests
{
    private const int VK_TAB = 9;
    private const int VK_A = 65;
    private const int VK_ESCAPE = 27;

    public static int Main()
    {
        int failures = 0;
        HomeworkState state = new HomeworkState();

        Check(state.KeyboardBlocked, "写作业模式默认应屏蔽键盘", ref failures);
        Check(state.ShouldBlockKey(VK_TAB), "Tab 应始终被保留为切换热键", ref failures);
        Check(state.ShouldBlockKey(VK_A), "默认状态应屏蔽普通按键", ref failures);
        Check(state.ShouldBlockKey(VK_ESCAPE), "键盘关闭时 Esc 应作为普通按键屏蔽", ref failures);

        state.ToggleKeyboard();
        Check(!state.KeyboardBlocked, "切换后应开启键盘", ref failures);
        Check(!state.ShouldBlockKey(VK_A), "键盘开启后普通按键应放行", ref failures);
        Check(!state.ShouldBlockKey(VK_ESCAPE), "键盘开启后 Esc 应作为普通按键放行", ref failures);
        Check(state.ShouldBlockKey(VK_TAB), "键盘开启后 Tab 仍应被保留", ref failures);

        state.ToggleKeyboard();
        Check(state.KeyboardBlocked, "再次切换应关闭键盘", ref failures);

        if (failures == 0)
        {
            Console.WriteLine("All homework tests passed.");
            return 0;
        }

        Console.WriteLine(failures + " homework test(s) failed.");
        return 1;
    }

    private static void Check(bool condition, string message, ref int failures)
    {
        if (!condition)
        {
            Console.WriteLine("FAIL: " + message);
            failures++;
        }
    }
}
