$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path

& (Join-Path $root 'verify_step1.ps1')
if ($LASTEXITCODE -ne 0) { throw 'Mouse-only exit verification failed.' }

& (Join-Path $root 'verify_step2.ps1')
if ($LASTEXITCODE -ne 0) { throw 'Homework mode verification failed.' }

Write-Output 'All KeyboardLock verifications passed.'
