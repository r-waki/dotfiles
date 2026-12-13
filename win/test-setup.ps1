$ErrorActionPreference = 'Stop'
$setup = Join-Path $PSScriptRoot 'setup.ps1'
$testDir = Join-Path ([System.IO.Path]::GetTempPath()) ([System.IO.Path]::GetRandomFileName())
$originalGlobal = $env:GIT_CONFIG_GLOBAL
$originalNoSystem = $env:GIT_CONFIG_NOSYSTEM

try {
    New-Item -ItemType Directory -Path $testDir | Out-Null
    $env:GIT_CONFIG_GLOBAL = Join-Path $testDir 'gitconfig'
    $env:GIT_CONFIG_NOSYSTEM = '1'

    & $setup -WhatIf
    if (Test-Path $env:GIT_CONFIG_GLOBAL) {
        throw 'WhatIf created the Git configuration.'
    }

    & $setup
    if ($LASTEXITCODE -ne 0) { throw 'Initial setup failed.' }
    $first = Get-Content -Raw $env:GIT_CONFIG_GLOBAL
    $expected = @{
        'user.name' = 'r-waki'
        'user.email' = 'r.wakeyii@gmail.com'
        'gpg.format' = 'openpgp'
        'alias.new-branch' = 'branch -b'
        'alias.unstage' = 'reset -q HEAD --'
    }
    foreach ($key in $expected.Keys) {
        $actual = @(git config --global --get-all $key)
        if ($LASTEXITCODE -ne 0 -or $actual.Count -ne 1 -or $actual[0] -cne $expected[$key]) {
            throw "Unexpected value for $key."
        }
    }

    & $setup
    if ((Get-Content -Raw $env:GIT_CONFIG_GLOBAL) -cne $first) {
        throw 'Repeated setup changed the Git configuration.'
    }

    git config --global user.name 'Another User'
    if ($LASTEXITCODE -ne 0) { throw 'Could not create conflict.' }
    git config --global --unset user.email
    if ($LASTEXITCODE -ne 0) { throw 'Could not create missing setting.' }
    $beforeConflict = Get-Content -Raw $env:GIT_CONFIG_GLOBAL
    $failed = $false
    try { & $setup } catch { $failed = $true }
    if (-not $failed -or (Get-Content -Raw $env:GIT_CONFIG_GLOBAL) -cne $beforeConflict) {
        throw 'Conflicting configuration was not safely rejected.'
    }

    Write-Host 'Windows setup tests passed.'
} finally {
    $env:GIT_CONFIG_GLOBAL = $originalGlobal
    $env:GIT_CONFIG_NOSYSTEM = $originalNoSystem
    if (Test-Path $testDir) {
        Remove-Item -LiteralPath $testDir -Recurse -Force
    }
}
