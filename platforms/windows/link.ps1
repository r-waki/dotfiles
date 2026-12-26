[CmdletBinding(SupportsShouldProcess = $true)]
param()

$ErrorActionPreference = 'Stop'

if ($env:OS -ne 'Windows_NT') {
    throw 'Run this script in PowerShell on Windows, not in WSL.'
}

$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path

$links = @(
    @{ RelativePath = '.config\nvim'; Source = 'home\config\nvim\.config\nvim' }
    @{ RelativePath = '.gitconfig'; Source = 'home\config\git\.gitconfig' }
    @{ RelativePath = 'Documents\PowerShell\Microsoft.PowerShell_profile.ps1'; Source = 'home\shell\powershell\Microsoft.PowerShell_profile.ps1' }
    @{ RelativePath = '.glzr\glazewm\config.yaml'; Source = 'home\config\glazewm\.glzr\glazewm\config.yaml' }
    @{ RelativePath = '.agents\skills'; Source = '.agents\skills' }
)

$errors = @()
foreach ($link in $links) {
    try {
        $source = Join-Path $repo $link.Source
        $target = Join-Path $HOME $link.RelativePath
        $targetParent = Split-Path $target -Parent

        if (-not (Test-Path -LiteralPath $source)) {
            throw "Source does not exist: $source"
        }

        if (-not (Test-Path -LiteralPath $target)) {
            if ($PSCmdlet.ShouldProcess($target, "Create symbolic link to $source")) {
                New-Item -ItemType Directory -Path $targetParent -Force | Out-Null
                New-Item -ItemType SymbolicLink -Path $target -Target $source | Out-Null
                Write-Host "Linked: $target -> $source"
            }
            continue
        }

        $existing = Get-Item -LiteralPath $target -Force
        if ($existing.LinkType -eq 'SymbolicLink' -and
            [IO.Path]::GetFullPath($existing.Target) -eq [IO.Path]::GetFullPath($source)) {
            Write-Host "Already linked: $target"
            continue
        }

        throw "Conflicting path exists: $target. Move it aside before running this script."
    } catch {
        $errors += $_.Exception.Message
    }
}

if ($errors.Count -gt 0) {
    Write-Error ("Linking completed with errors:`n - " + ($errors -join "`n - "))
    exit 1
}
