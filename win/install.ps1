$ErrorActionPreference = 'Stop'

if ($env:OS -ne 'Windows_NT') {
    throw 'Run this script in PowerShell on Windows, not in WSL.'
}

$scoop = Get-Command scoop -ErrorAction Stop
$manifestPath = Join-Path $PSScriptRoot '..\scoopfile.json'
$manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json

foreach ($bucket in $manifest.buckets) {
    $existingBuckets = @(& $scoop.Source bucket list | Select-String -SimpleMatch $bucket)
    if ($existingBuckets.Count -eq 0) {
        & $scoop.Source bucket add $bucket
    }
}

foreach ($app in $manifest.apps) {
    & $scoop.Source install $app
}
