[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [string]$UserName,

    [Parameter(Mandatory = $true)]
    [string]$UserEmail,

    [string]$ConfigPath = (Join-Path $HOME '.gitconfig_local')
)

$ErrorActionPreference = 'Stop'

if ($env:OS -ne 'Windows_NT') {
    throw 'Run this script in PowerShell on Windows, not in WSL.'
}

$git = Get-Command git -CommandType Application -ErrorAction Stop | Select-Object -First 1
$settings = @(
    @{ Key = 'user.name'; Value = $UserName }
    @{ Key = 'user.email'; Value = $UserEmail }
)

$pending = @()
$conflicts = @()
foreach ($setting in $settings) {
    $values = @(& $git.Source config --file $ConfigPath --get-all $setting.Key)
    $exitCode = $LASTEXITCODE
    if ($exitCode -eq 1) {
        $pending += $setting
    } elseif ($exitCode -ne 0) {
        throw "Failed to read Git setting $($setting.Key) from $ConfigPath (exit code $exitCode)."
    } elseif ($values.Count -eq 1 -and $values[0] -ceq $setting.Value) {
        Write-Host "Already configured: $($setting.Key)"
    } else {
        $conflicts += $setting.Key
    }
}

if ($conflicts.Count -gt 0) {
    throw "Conflicting Git settings in $ConfigPath`: $($conflicts -join ', '). No settings were changed."
}

foreach ($setting in $pending) {
    if ($PSCmdlet.ShouldProcess($ConfigPath, "Set $($setting.Key)")) {
        & $git.Source config --file $ConfigPath --add $setting.Key $setting.Value
        if ($LASTEXITCODE -ne 0) {
            throw "Failed to set $($setting.Key) in $ConfigPath (exit code $LASTEXITCODE)."
        }
        Write-Host "Configured: $($setting.Key)"
    }
}
