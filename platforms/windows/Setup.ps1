#Requires -Version 5.1
#Requires -RunAsAdministrator
param([Parameter(Mandatory=$true)][ValidateSet('Install','Uninstall')][string]$Action)
$ErrorActionPreference = 'Stop'
$expectedHash = '@DLL_SHA256@'
$expectedCpu = '@CPU@'
$cpu = (Get-CimInstance -ClassName Win32_Processor | Select-Object -First 1).Architecture
if (($cpu -ne 9 -and $cpu -ne 12) -or
    ($cpu -eq 9 -and $expectedCpu -ne 'AMD64') -or
    ($cpu -eq 12 -and $expectedCpu -ne 'ARM64') -or
    $env:PROCESSOR_ARCHITECTURE -ne $expectedCpu) {
    throw 'Use native 64-bit PowerShell and the matching x64 or ARM64 package.'
}
$dir = Join-Path ([Environment]::GetFolderPath('ProgramFiles')) 'AlifboX Keyboard'
$path = Join-Path $dir 'AlifboX.dll'
$key = 'HKLM:\SOFTWARE\Classes\CLSID\{80771DF8-44B6-4432-9F52-11D5BEB93FB8}'
function Assert-PackageFile([string]$file) {
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $expectedHash) {
        throw 'DLL hash mismatch. Use the original package for this version.'
    }
}
function Invoke-Registration([string]$flags) {
    $proc = Start-Process -FilePath "$env:SystemRoot\System32\regsvr32.exe" -Wait -PassThru -ArgumentList ($flags + ' "' + $path + '"')
    if ($proc.ExitCode -ne 0) { throw "regsvr32 failed with exit code $($proc.ExitCode)" }
}
if (Test-Path -LiteralPath $dir) {
    if ((Get-Item -LiteralPath $dir).Attributes -band [IO.FileAttributes]::ReparsePoint) {
        throw 'Refusing redirected installation directory.'
    }
}
if ($Action -eq 'Install') {
    $source = Join-Path $PSScriptRoot 'AlifboX.dll'
    Assert-PackageFile $source
    if ((Test-Path -LiteralPath $key) -or (Test-Path -LiteralPath $path)) {
        throw 'Existing installation found. Uninstall it with its original package first.'
    }
    [void][IO.Directory]::CreateDirectory($dir)
    [IO.File]::Copy($source, $path, $false)
    try {
        Assert-PackageFile $path
        Invoke-Registration '/s'
    } catch {
        if (!(Test-Path -LiteralPath $key)) { Remove-Item -LiteralPath $path }
        throw
    }
    Write-Host 'Installed. Enable Uzbek (Latin) and select AlifboX with Win+Space.'
} else {
    Assert-PackageFile $path
    if (Test-Path -LiteralPath $key) {
        if ((Get-Item -LiteralPath "$key\InprocServer32").GetValue('') -ne $path) {
            throw 'The registered DLL belongs to a different installation.'
        }
        Invoke-Registration '/s /u'
    }
    try { Remove-Item -LiteralPath $path }
    catch { throw 'DLL still in use. Sign out and back in, then repeat Uninstall.' }
    if (!(Get-ChildItem -LiteralPath $dir -Force)) { [IO.Directory]::Delete($dir) }
    Write-Host 'AlifboX keyboard removed.'
}
