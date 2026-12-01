# 图标资产

- `KeyboardLock.png`：AI 生成的图标源图（1536×1536）。
- `KeyboardLock.ico`：由源图生成的多尺寸 Windows 图标（16/24/32/48/64/128/256）。

二者为二进制资产，已在 `.gitignore` 中排除，请保留在本地 `assets` 目录；`build.ps1` 与 `setup.nsi` 依赖 `assets/KeyboardLock.ico`。
