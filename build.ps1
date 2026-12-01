$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$csc = 'C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$homeworkTestExe = Join-Path $root 'HomeworkStateTests.exe'
$appExe = Join-Path $root 'KeyboardLock.exe'

& $csc /nologo /target:exe /out:"$homeworkTestExe" `
    (Join-Path $root 'HomeworkStateTests.cs') `
    (Join-Path $root 'HomeworkState.cs')

if ($LASTEXITCODE -ne 0) { throw 'Homework test compilation failed.' }

& $homeworkTestExe
if ($LASTEXITCODE -ne 0) { throw 'Homework tests failed.' }

& $csc /nologo /target:winexe /platform:anycpu `
    /reference:System.dll `
    /reference:System.Drawing.dll `
    /reference:System.Windows.Forms.dll `
    /win32manifest:"$(Join-Path $root 'app.manifest')" `
    /win32icon:"$(Join-Path $root 'assets\KeyboardLock.ico')" `
    /out:"$appExe" `
    (Join-Path $root 'Program.cs') `
    (Join-Path $root 'HomeworkState.cs')

if ($LASTEXITCODE -ne 0) { throw 'Application compilation failed.' }

Write-Output "Build succeeded: $appExe"
