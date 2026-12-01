; 键盘锁 Windows 安装程序
!define APPNAME "键盘锁"
!define APPFILE "KeyboardLock.exe"
!define VERSION "1.0.0"
!define PUBLISHER "KeyboardLock"
!define INSTALLDIR "$LOCALAPPDATA\KeyboardLock"

Unicode True
Name "${APPNAME}"
OutFile "dist\KeyboardLockSetup.exe"
InstallDir "${INSTALLDIR}"
InstallDirRegKey HKCU "Software\KeyboardLock" "InstallDir"
RequestExecutionLevel user
Icon "assets\KeyboardLock.ico"
UninstallIcon "assets\KeyboardLock.ico"

!include "MUI2.nsh"
!define MUI_ICON "assets\KeyboardLock.ico"
!define MUI_UNICON "assets\KeyboardLock.ico"
!define MUI_ABORTWARNING

!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "SimpChinese"

Section "Install"
    SetOutPath "$INSTDIR"
    File "KeyboardLock.exe"
    File "assets\KeyboardLock.ico"
    File "README.md"

    WriteRegStr HKCU "Software\KeyboardLock" "InstallDir" "$INSTDIR"

    WriteUninstaller "$INSTDIR\Uninstall.exe"

    CreateDirectory "$SMPROGRAMS\键盘锁"
    CreateShortcut "$SMPROGRAMS\键盘锁\键盘锁.lnk" "$INSTDIR\${APPFILE}" "" "$INSTDIR\KeyboardLock.ico"
    CreateShortcut "$SMPROGRAMS\键盘锁\卸载键盘锁.lnk" "$INSTDIR\Uninstall.exe"
    CreateShortcut "$DESKTOP\键盘锁.lnk" "$INSTDIR\${APPFILE}" "" "$INSTDIR\KeyboardLock.ico"

    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\KeyboardLock" "DisplayName" "${APPNAME}"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\KeyboardLock" "DisplayVersion" "${VERSION}"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\KeyboardLock" "Publisher" "${PUBLISHER}"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\KeyboardLock" "DisplayIcon" "$INSTDIR\KeyboardLock.ico"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\KeyboardLock" "UninstallString" '"$INSTDIR\Uninstall.exe"'
    WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\KeyboardLock" "NoModify" 1
    WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\KeyboardLock" "NoRepair" 1
SectionEnd

Section "Uninstall"
    Delete "$INSTDIR\KeyboardLock.exe"
    Delete "$INSTDIR\KeyboardLock.ico"
    Delete "$INSTDIR\README.md"
    Delete "$INSTDIR\Uninstall.exe"
    RMDir "$INSTDIR"

    Delete "$SMPROGRAMS\键盘锁\键盘锁.lnk"
    Delete "$SMPROGRAMS\键盘锁\卸载键盘锁.lnk"
    RMDir "$SMPROGRAMS\键盘锁"
    Delete "$DESKTOP\键盘锁.lnk"

    DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\KeyboardLock"
    DeleteRegKey HKCU "Software\KeyboardLock"
SectionEnd
