public sealed class HomeworkState
{
    private const int VK_TAB = 9;
    private bool keyboardBlocked = true;

    public bool KeyboardBlocked
    {
        get { return keyboardBlocked; }
    }

    public void ToggleKeyboard()
    {
        keyboardBlocked = !keyboardBlocked;
    }

    public bool ShouldBlockKey(int virtualKey)
    {
        if (virtualKey == VK_TAB)
        {
            return true;
        }

        return keyboardBlocked;
    }
}
