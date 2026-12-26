[CmdletBinding(SupportsShouldProcess = $true)]
param()

$ErrorActionPreference = 'Stop'

if ($env:OS -ne 'Windows_NT') {
    throw 'Run this script in PowerShell on Windows, not in WSL.'
}

$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path

$links = @(
    @{ RelativePath = '.bashrc'; Source = 'home\shell\.bashrc' }
    @{ RelativePath = '.bash_aliases'; Source = 'home\shell\.bash_aliases' }
    @{ RelativePath = '.zshrc'; Source = 'home\shell\.zshrc' }
    @{ RelativePath = '.tmux.conf'; Source = 'home\terminal\.tmux.conf' }
    @{ RelativePath = '.config\starship.toml'; Source = 'home\terminal\.config\starship.toml' }
    @{ RelativePath = '.config\nvim'; Source = 'home\nvim\.config\nvim' }
    @{ RelativePath = '.agents\skills'; Source = '.agents\skills' }
)

foreach ($link in $links) {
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
}
