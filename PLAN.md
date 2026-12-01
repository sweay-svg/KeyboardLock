# 键盘锁实施计划

**目标：** 提供一个可双击运行的 Windows 键盘锁工具，支持全屏清洁和写作业两种模式。

**架构：** 使用 WinForms 全屏界面、置顶悬浮窗和 Windows 低级键盘钩子。

**技术栈：** C#、.NET Framework、WinForms、Windows Low-Level Keyboard Hook。

## 文件结构

- `Program.cs`：模式选择、全屏界面、悬浮窗和键盘钩子。
- `HomeworkState.cs`：写作业模式的键盘开关状态。
- `HomeworkStateTests.cs`：键盘开关与按键路由测试。
- `build.ps1`：编译测试程序和主程序。
- `app.manifest`：Windows DPI 感知配置。
- `setup.nsi`：NSIS 安装包脚本。
- `README.md`：使用方法和限制说明。

## 当前验收标准

1. 全屏清洁模式屏蔽普通键盘输入。
2. 写作业模式默认关闭键盘输入。
3. Tab 和按钮可以切换写作业模式的键盘状态。
4. 鼠标悬停不会切换键盘状态。
5. Esc 不会触发退出。
6. 两个模式均可通过鼠标退出。
7. 程序退出后自动卸载键盘钩子。
