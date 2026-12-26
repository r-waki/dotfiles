$ErrorActionPreference = 'Stop'

if ($env:OS -ne 'Windows_NT') {
    throw 'Run this script in PowerShell on Windows, not in WSL.'
}

$scoop = Get-Command scoop -ErrorAction Stop
$manifestPath = Join-Path $PSScriptRoot 'scoopfile.json'
& $scoop.Source import $manifestPath
