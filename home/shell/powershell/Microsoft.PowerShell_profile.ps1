Import-Module posh-git -ErrorAction Stop
oh-my-posh init pwsh | Invoke-Expression
Set-Alias -Name ll -Value Get-ChildItem

if (Test-Path -LiteralPath 'D:\') {
    $env:GHQ_ROOT = 'D:\ghq'
}

function fzf-select {
    param(
        [Parameter(ValueFromPipeline = $true)]
        [string]$InputObject
    )

    begin {
        $items = [System.Collections.Generic.List[string]]::new()
    }

    process {
        $items.Add($InputObject)
    }

    end {
        if ($items.Count -gt 0) {
            $items | fzf --height 40% --reverse
        }
    }
}

function fzf-switch-branch {
    $branch = git branch --format='%(refname:short)' | fzf-select
    if ($LASTEXITCODE -eq 0 -and $branch) {
        git switch -- $branch
    }
}

Set-Alias -Name fbr -Value fzf-switch-branch

function fghq-cd {
    $repository = ghq list -p | fzf-select
    if ($LASTEXITCODE -eq 0 -and $repository) {
        Set-Location -LiteralPath $repository
    }
}

Set-Alias -Name fghq -Value fghq-cd

function which {
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Name
    )

    $command = Get-Command -Name $Name -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($null -eq $command) {
        return
    }

    if ($command.CommandType -eq 'Application') {
        $command.Source
    } else {
        $command.Definition
    }
}
