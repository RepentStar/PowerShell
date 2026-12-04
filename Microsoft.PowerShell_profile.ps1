# Keep PowerShell and native tools (notably fd/fzf used by PSFzf) on the same encoding. Windows may otherwise start the console on code page 936, which causes UTF-8 Chinese file names to be decoded as garbled text.
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
[Console]::InputEncoding = $utf8NoBom
[Console]::OutputEncoding = $utf8NoBom
$global:OutputEncoding = $utf8NoBom

$profileFunctionsBefore = @{}
Get-ChildItem Function:\ | ForEach-Object { $profileFunctionsBefore[$_.Name] = $_ }
$profileAliasesBefore = @{}
Get-ChildItem Alias:\ | ForEach-Object { $profileAliasesBefore[$_.Name] = $_ }

# Remove build in Alias
@(
    'rm', 'rmdir', 'mv', 'cp', 'cat', 'curl', 'wget',
    'diff', 'sort', 'tee', 'echo', 'sleep', 'where'
) | ForEach-Object {
    if (Get-Alias $_ -ErrorAction SilentlyContinue) {
        Remove-Alias $_ -Force -ErrorAction SilentlyContinue
    }
}

# Alias
Set-Alias nv nvim -Force -Option AllScope

# zsh-style parent-directory shortcuts
function ..   { Set-Location .. }
function ...  { Set-Location ../.. }
function .... { Set-Location ../../.. }

# starship
if (Get-Command starship -ErrorAction SilentlyContinue) {
    Invoke-Expression (&starship init powershell)
} else {
    Write-Warning 'starship not found. Skipping prompt setup.'
}

# zoxide
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
} else {
    Write-Warning 'zoxide not found. Skipping directory navigation setup.'
}

# Command-line editing and history predictions
try {
    Import-Module PSReadLine -ErrorAction Stop
} catch {
    Write-Warning "Failed to load PSReadLine: $($_.Exception.Message)"
}

# Custom modules
foreach ($moduleName in 'Terminal-Icons', 'PSFzf') {
    try {
        Import-Module $moduleName -ErrorAction Stop
    } catch {
        Write-Warning "Failed to load ${moduleName}: $($_.Exception.Message)"
    }
}

# PSReadLine options
$psReadLineAvailable = [bool](Get-Command Set-PSReadLineOption -ErrorAction SilentlyContinue)
if ($psReadLineAvailable) {
    Set-PSReadLineOption -BellStyle None -EditMode Windows
    # Prediction and ListView require a terminal with VT support.
    if ($env:TERM -ne 'dumb' -and $Host.UI.SupportsVirtualTerminal -and -not [Console]::IsOutputRedirected) {
        Set-PSReadLineOption -PredictionSource History -PredictionViewStyle ListView
    }
    Set-PSReadLineKeyHandler -Key 'Ctrl+z' -Function Undo
    Set-PSReadLineOption -Colors @{
        Parameter = '#98FB98'
    }
}

# 开启 Ctrl+T（路径）和 Ctrl+R（历史）
if ($psReadLineAvailable -and (Get-Command Set-PsFzfOption -ErrorAction SilentlyContinue)) {
    Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
}

# Import after setting EditMode because Set-PSReadLineOption resets key bindings.
try {
    Import-Module PSCompletions -ErrorAction Stop
} catch {
    Write-Warning "Failed to load PSCompletions: $($_.Exception.Message)"
}

# 用 fd 生成递归文件列表：更快，自动尊重 .gitignore、跳过 .git
$env:FZF_CTRL_T_COMMAND = 'fd --type f --hidden --follow --exclude .git'

# Autocomplete
$completionsDir = Join-Path $PSScriptRoot 'Completions'
. (Join-Path $completionsDir '_bat.ps1')
. (Join-Path $completionsDir '_fd.ps1')
. (Join-Path $completionsDir '_zoxide.ps1')
. (Join-Path $completionsDir '_onomedit.ps1')
. (Join-Path $completionsDir 'psc_onomedit.ps1')

# Function
$functionsDir = Join-Path $PSScriptRoot 'Functions'
if (-not (Test-Path $functionsDir)) {
    Write-Warning "Functions directory not found: $functionsDir"
} else {
    Get-ChildItem -Path $functionsDir -Filter *.ps1 -File | ForEach-Object {
        try {
            . $_.FullName
        } catch {
            Write-Warning "Failed to load $($_.Name): $_"
        }
    }
}

$profileFunctions = @(
    Get-ChildItem Function:\ | Where-Object {
        $isProfileFunction = $_.ScriptBlock.File -and (
            $_.ScriptBlock.File -eq $PROFILE -or
            $_.ScriptBlock.File.StartsWith(
                $functionsDir + [IO.Path]::DirectorySeparatorChar,
                [StringComparison]::OrdinalIgnoreCase
            )
        )
        $isProfileFunction -and (
            -not $profileFunctionsBefore.ContainsKey($_.Name) -or
            -not [object]::ReferenceEquals($profileFunctionsBefore[$_.Name], $_)
        )
    } | ForEach-Object Name
)
$profileAliases = @(
    Get-ChildItem Alias:\ | Where-Object {
        -not $_.Source -and (
            -not $profileAliasesBefore.ContainsKey($_.Name) -or
            -not [object]::ReferenceEquals($profileAliasesBefore[$_.Name], $_)
        )
    } | ForEach-Object Name
)
$global:PowerShellProfileManagedCommands = @{
    Functions = $profileFunctions
    Aliases   = $profileAliases
}
Remove-Variable profileFunctionsBefore, profileAliasesBefore, profileFunctions, profileAliases -ErrorAction Ignore
