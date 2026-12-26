[CmdletBinding(SupportsShouldProcess = $true)]
param()

$ErrorActionPreference = 'Stop'

if ($env:OS -ne 'Windows_NT') {
    throw 'Run this script in PowerShell on Windows, not in WSL.'
}

$git = Get-Command git -CommandType Application -ErrorAction Stop | Select-Object -First 1
$settings = @(
    @{ Key = 'user.name'; Value = 'r-waki' }
    @{ Key = 'user.email'; Value = 'r.wakeyii@gmail.com' }
    @{ Key = 'gpg.format'; Value = 'openpgp' }
    @{ Key = 'alias.new-branch'; Value = 'branch -b' }
    @{ Key = 'alias.unstage'; Value = 'reset -q HEAD --' }
)

$pending = @()
$conflicts = @()
foreach ($setting in $settings) {
    $values = @(& $git.Source config --global --get-all $setting.Key)
    $exitCode = $LASTEXITCODE
    if ($exitCode -eq 1) {
        $pending += $setting
    } elseif ($exitCode -ne 0) {
        throw "Failed to read global Git setting $($setting.Key) (exit code $exitCode)."
    } elseif ($values.Count -eq 1 -and $values[0] -ceq $setting.Value) {
        Write-Host "Already configured: $($setting.Key)"
    } else {
        $conflicts += $setting.Key
    }
}

if ($conflicts.Count -gt 0) {
    throw "Conflicting global Git settings: $($conflicts -join ', '). No settings were changed. Inspect them with git config --global --list --show-origin."
}

foreach ($setting in $pending) {
    if ($PSCmdlet.ShouldProcess("global Git configuration", "Set $($setting.Key) to $($setting.Value)")) {
        & $git.Source config --global --add $setting.Key $setting.Value
        if ($LASTEXITCODE -ne 0) {
            throw "Failed to set $($setting.Key) (exit code $LASTEXITCODE). Earlier settings may have been applied."
        }
        Write-Host "Configured: $($setting.Key)"
    }
}
