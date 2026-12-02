#-------------------------------------------------------------------------------------------------
# File:        q9env.ps1
#
# Description: Sets the environment of a PowerShell session for the Q9 SDK on Windows: Q9SDK (from
#              the place of this file), PATH, the host letter and folder of the development system,
#              and optionally a build configuration. Environment variables stay in the session,
#              so it can be run or dot-sourced:
#                  .\q9env.ps1 [-Config WQQ | -List | -Help]
#              Settings that belong to one machine (tool locations) are read from
#              %USERPROFILE%\.config\q9\env.ps1 when that file exists; it is not part of any
#              repository.
# Owner:       afoe / cla
# Version:     0.10
#
# This file is part of the Q9-Forge repository. See https://github.com/Q9-Forge.
#
# Edition History
#---------+-----+--------------------------------------------------------------------------+------
# Date    | Ver.| Description                                                              | By
#---------+-----+--------------------------------------------------------------------------+------
# 26-12-02| 0.10| Initial version (counterpart of q9env.sh)                                | cla
#---------+-----+--------------------------------------------------------------------------+------
#
# Variables set
#   Q9SDK          root of the SDK
#   Q9_HOST        system letter of this machine (W)
#   Q9_HOSTDIR     folder below DEVTOOLS of this machine (WINDOWS_X86_64)
#   Q9_CONFIG      the configuration given with -Config (its first letter must be Q9_HOST)
#   Q9_LOCAL_ENV   local settings file to read (default %USERPROFILE%\.config\q9\env.ps1)

param(
    [string]$Config = '',
    [switch]$List,
    [switch]$Help
)

$sdk = $PSScriptRoot
$env:Q9SDK = $sdk
$env:Q9_HOST = 'W'
$env:Q9_HOSTDIR = 'WINDOWS_X86_64'

$confFile = Join-Path $sdk 'Q9\SYS\qmake.conf'

if ($Help) {
    Write-Host "usage: .\q9env.ps1 [-Config CONFIG | -List | -Help]"
    Write-Host "  sets Q9SDK, PATH, Q9_HOST (W) and Q9_HOSTDIR (WINDOWS_X86_64)"
    Write-Host "  -Config   a configuration of qmake.conf that starts with W; sets Q9_CONFIG"
    Write-Host "  -List     list the configurations"
    return
}

if ($List) {
    if (-not (Test-Path $confFile)) {
        Write-Error "q9env: no $confFile"
        return
    }
    $names = Select-String -Path $confFile -Pattern '^\[([A-Z0-9]{3})\]' |
        ForEach-Object { $_.Matches[0].Groups[1].Value }
    Write-Host 'Configurations that start on this machine (W):'
    Write-Host (($names | Where-Object { $_.StartsWith('W') }) -join ' ')
    Write-Host 'All configurations:'
    Write-Host ($names -join ' ')
    return
}

# PATH: the tools of this system, and the older output folder while it still exists.
foreach ($dir in @((Join-Path $sdk 'DEVTOOLS\WINDOWS_X86_64\BIN'), (Join-Path $sdk 'Windows\CMDS'))) {
    if ((Test-Path $dir) -and (($env:PATH -split ';') -notcontains $dir)) {
        $env:PATH = "$dir;$env:PATH"
    }
}

# Settings of this machine.
if (-not $env:Q9_LOCAL_ENV) {
    $env:Q9_LOCAL_ENV = Join-Path $env:USERPROFILE '.config\q9\env.ps1'
}
if (Test-Path $env:Q9_LOCAL_ENV) {
    . $env:Q9_LOCAL_ENV
}

if ($Config -ne '') {
    if ($Config -cnotmatch '^[A-Z0-9]{3}$') {
        Write-Error "q9env: '$Config' is not a configuration name (three capital letters)"
        return
    }
    if (-not $Config.StartsWith('W')) {
        Write-Error "q9env: configuration $Config does not start on this machine (system letter W)"
        return
    }
    $env:Q9_CONFIG = $Config
}

$suffix = ''
if ($env:Q9_CONFIG) { $suffix = " config=$($env:Q9_CONFIG)" }
Write-Host "Q9SDK=$sdk host=W (WINDOWS_X86_64)$suffix"

