# 键盘锁

Windows 键盘锁定工具，支持全屏清洁与写作业两种模式，无需管理员权限。

## 安装

运行 `KeyboardLockSetup.exe` 安装程序，默认安装到 `%LOCALAPPDATA%\KeyboardLock`，并创建桌面与开始菜单快捷方式。安装包支持静默安装：`KeyboardLockSetup.exe /S`。可通过开始菜单中的“卸载键盘锁”或系统“应用和功能”卸载。

也可以不安装，直接双击绿色版 `KeyboardLock.exe`，选择需要的模式。

## 图标与界面

程序图标位于 `assets/KeyboardLock.ico`，源图为 `assets/KeyboardLock.png`（由 AI 生成，已内置到 exe 与安装包中）。

## 全屏清洁模式

- 屏蔽普通键盘输入和常见快捷键。
- 清洁结束后，用鼠标点击“结束清洁”按钮退出。

## 写作业模式

- 显示置顶悬浮窗，默认关闭键盘输入。
- 按 `Tab` 可切换键盘开关。
- 也可点击“开启键盘/关闭键盘”按钮切换。
- 用鼠标点击“退出”按钮或窗口右上角关闭按钮退出。

程序退出时会自动卸载键盘钩子，键盘恢复正常。

## 限制与应急

- 程序不会屏蔽 `Ctrl + Alt + Del` 等 Windows 安全组合键。
- 如遇异常，可按 `Ctrl + Alt + Del` 打开任务管理器，结束 `KeyboardLock` 进程。
- 进程结束后，系统会自动移除该进程的低级键盘钩子。
- 个别厂商专用硬件按键或系统级快捷键可能无法由普通应用拦截。

## 从源码重新编译

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\build.ps1"
```

运行功能验证：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\verify.ps1"
```
