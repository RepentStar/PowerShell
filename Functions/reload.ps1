function reload {
    $managedCommandsBefore = $global:PowerShellProfileManagedCommands
    $functionsBefore = @{}
    Get-ChildItem Function:\ | ForEach-Object { $functionsBefore[$_.Name] = $_.Definition }

    $aliasesBefore = @{}
    Get-ChildItem Alias:\ | ForEach-Object { $aliasesBefore[$_.Name] = $_.Definition }

    . $PROFILE

    $managedCommandsAfter = $global:PowerShellProfileManagedCommands
    if ($managedCommandsBefore -and $managedCommandsAfter) {
        foreach ($name in @($managedCommandsBefore.Functions)) {
            if ($name -notin @($managedCommandsAfter.Functions)) {
                Remove-Item -LiteralPath "Function:\$name" -Force -ErrorAction Ignore
            }
        }
        foreach ($name in @($managedCommandsBefore.Aliases)) {
            if ($name -notin @($managedCommandsAfter.Aliases)) {
                Remove-Alias -Name $name -Scope Global -Force -ErrorAction Ignore
            }
        }
    }

    # Dot-sourcing inside a function body defines the loaded commands in this
    # function's scope, where they are discarded once reload returns. Promote
    # what the profile changed into the global scope, otherwise edited files
    # keep their previous definitions.
    $reloaded = @(
        foreach ($fn in Get-ChildItem Function:\) {
            if ($functionsBefore[$fn.Name] -ne $fn.Definition) {
                Set-Item -Path "function:global:$($fn.Name)" -Value $fn.ScriptBlock
                $fn.Name
            }
        }
    )

    foreach ($alias in Get-ChildItem Alias:\) {
        if ($aliasesBefore[$alias.Name] -ne $alias.Definition) {
            Set-Alias -Name $alias.Name -Value $alias.Definition -Scope Global -Force
        }
    }

    if ($reloaded) {
        Write-Host "$($Gruvbox.Gray)Reloaded: $($reloaded -join ', ')$($Gruvbox.Reset)"
    }
    Write-Host "$($Gruvbox.Green)$($Gruvbox.Bold)Profile reloaded!$($Gruvbox.Reset)"
}
