param(
    [string] $ProfilePath = (Join-Path $PSScriptRoot '../Microsoft.PowerShell_profile.ps1')
)

$ErrorActionPreference = 'Stop'
$ProfilePath = (Resolve-Path -LiteralPath $ProfilePath).Path
$PROFILE = $ProfilePath

function Assert-Condition {
    param([bool] $Condition, [string] $Message)
    if (-not $Condition) { throw $Message }
    Write-Host "PASS: $Message"
}

# Run in a fresh pwsh -NoProfile process: the real profile and modules are used.
# Background job IDs and event subscription IDs have independent counters.
$unrelatedJob = Start-Job -ScriptBlock { 'unrelated job' }
$global:ProfileIdleTestCalls = 0
$otherJob = Register-EngineEvent -SourceIdentifier PowerShell.OnIdle -Action {
    $global:ProfileIdleTestCalls++
}
$otherSubscription = Get-EventSubscriber -SourceIdentifier PowerShell.OnIdle |
    Where-Object Action -EQ $otherJob

try {
    . $ProfilePath
    $subscriptions = @(Get-EventSubscriber -SourceIdentifier PowerShell.OnIdle)
    Assert-Condition ($otherSubscription.SubscriptionId -in $subscriptions.SubscriptionId) 'Initial load preserves another module''s idle subscription'
    Assert-Condition ($subscriptions.Count -eq 2) 'Initial load schedules one icon import alongside the other subscriber'
    Assert-Condition (-not (Get-Module Terminal-Icons)) 'Icon import remains deferred'

    reload
    reload
    $subscriptions = @(Get-EventSubscriber -SourceIdentifier PowerShell.OnIdle)
    Assert-Condition ($otherSubscription.SubscriptionId -in $subscriptions.SubscriptionId) 'Repeated reload preserves the other subscriber'
    Assert-Condition ($subscriptions.Count -eq 2) 'Repeated reload keeps exactly one pending icon import'

    $null = New-Event -SourceIdentifier PowerShell.OnIdle
    # Allow queued event actions to finish on this runspace, with a bounded deadline.
    $deadline = [Diagnostics.Stopwatch]::StartNew()
    while ((-not (Get-Module Terminal-Icons) -or $global:ProfileIdleTestCalls -lt 1) -and
        $deadline.Elapsed.TotalSeconds -lt 10) {
        Start-Sleep -Milliseconds 10
    }
    Assert-Condition ([bool](Get-Module Terminal-Icons)) 'Idle event imports the real Terminal-Icons module globally'
    Assert-Condition ($global:ProfileIdleTestCalls -ge 1) 'The other module''s idle action executes'
    $subscriptions = @(Get-EventSubscriber -SourceIdentifier PowerShell.OnIdle)
    Assert-Condition ($subscriptions.Count -eq 1 -and $subscriptions[0].SubscriptionId -eq $otherSubscription.SubscriptionId) 'Icon action unregisters only itself'

    reload
    $subscriptions = @(Get-EventSubscriber -SourceIdentifier PowerShell.OnIdle)
    Assert-Condition ($subscriptions.Count -eq 1 -and $subscriptions[0].SubscriptionId -eq $otherSubscription.SubscriptionId) 'Reload after import preserves the other subscriber without scheduling another import'

    $before = $global:ProfileIdleTestCalls
    $null = New-Event -SourceIdentifier PowerShell.OnIdle
    $deadline.Restart()
    while ($global:ProfileIdleTestCalls -le $before -and $deadline.Elapsed.TotalSeconds -lt 5) {
        Start-Sleep -Milliseconds 10
    }
    Assert-Condition ($global:ProfileIdleTestCalls -gt $before) 'The other module keeps receiving later idle events'
    $text = Get-AdaptiveChildItem -LiteralPath (Split-Path $ProfilePath) | Out-String
    Assert-Condition ($text.Contains('Microsoft.PowerShell_profile.ps1')) 'ls still renders the profile directory'
} finally {
    Get-EventSubscriber -SourceIdentifier PowerShell.OnIdle -ErrorAction Ignore |
        Unregister-Event
    Get-Job | Where-Object { $_ -is [System.Management.Automation.PSEventJob] } |
        Remove-Job -Force
    Remove-Job -Job $unrelatedJob -Force
    Remove-Variable ProfileIdleTestCalls -Scope Global -ErrorAction Ignore
}
