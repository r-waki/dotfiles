$ErrorActionPreference = 'Stop'
$setup = Join-Path $PSScriptRoot 'setup.ps1'
$testDir = Join-Path ([System.IO.Path]::GetTempPath()) ([System.IO.Path]::GetRandomFileName())
$configPath = Join-Path $testDir 'gitconfig_local'

try {
    New-Item -ItemType Directory -Path $testDir | Out-Null

    & $setup -UserName 'r-waki' -UserEmail 'r-waki@example.com' -ConfigPath $configPath -WhatIf
    if (Test-Path $configPath) {
        throw 'WhatIf created the Git configuration.'
    }

    & $setup -UserName 'r-waki' -UserEmail 'r-waki@example.com' -ConfigPath $configPath
    if ($LASTEXITCODE -ne 0) { throw 'Initial setup failed.' }
    $first = Get-Content -Raw $configPath
    $expected = @{
        'user.name' = 'r-waki'
        'user.email' = 'r-waki@example.com'
    }
    foreach ($key in $expected.Keys) {
        $actual = @(git config --file $configPath --get-all $key)
        if ($LASTEXITCODE -ne 0 -or $actual.Count -ne 1 -or $actual[0] -cne $expected[$key]) {
            throw "Unexpected value for $key."
        }
    }

    & $setup -UserName 'r-waki' -UserEmail 'r-waki@example.com' -ConfigPath $configPath
    if ((Get-Content -Raw $configPath) -cne $first) {
        throw 'Repeated setup changed the Git configuration.'
    }

    git config --file $configPath user.name 'Another User'
    if ($LASTEXITCODE -ne 0) { throw 'Could not create conflict.' }
    git config --file $configPath --unset user.email
    if ($LASTEXITCODE -ne 0) { throw 'Could not create missing setting.' }
    $beforeConflict = Get-Content -Raw $configPath
    $failed = $false
    try {
        & $setup -UserName 'r-waki' -UserEmail 'r-waki@example.com' -ConfigPath $configPath
    } catch {
        $failed = $true
    }
    if (-not $failed -or (Get-Content -Raw $configPath) -cne $beforeConflict) {
        throw 'Conflicting configuration was not safely rejected.'
    }

    Write-Host 'Windows setup tests passed.'
} finally {
    if (Test-Path $testDir) {
        Remove-Item -LiteralPath $testDir -Recurse -Force
    }
}
