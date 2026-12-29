# Keep PowerShell and native tools (notably fd/fzf used by PSFzf) on the same encoding. Windows may otherwise start the console on code page 936, which causes UTF-8 Chinese file names to be decoded as garbled text.
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
[Console]::InputEncoding = $utf8NoBom
[Console]::OutputEncoding = $utf8NoBom
$global:OutputEncoding = $utf8NoBom
$env:LANG = 'zh_CN.UTF-8'
Remove-Item Env:LC_ALL, Env:LC_CTYPE -ErrorAction SilentlyContinue

# Gruvbox output colors, shared with starship.toml and the nvim theme
. (Join-Path $PSScriptRoot 'gruvbox.ps1')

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

# Starship config syncs with this repo; cmd relies on a user-level setx (see README).
$env:STARSHIP_CONFIG = Join-Path $PSScriptRoot 'starship.toml'

# starship / zoxide: dot-source cached init output instead of spawning the exe
# twice per startup. Cache is keyed on the exe's LastWriteTimeUtc, so a tool
# upgrade regenerates it automatically on the next launch.
$profileCacheDir = Join-Path $env:LOCALAPPDATA 'pwsh-profile-cache'
if (-not (Test-Path $profileCacheDir)) {
    $null = New-Item -ItemType Directory -Path $profileCacheDir
}
foreach ($profileTool in @(
    @{ Name = 'starship'; InitArgs = @('init', 'powershell', '--print-full-init') }
    @{ Name = 'zoxide';   InitArgs = @('init', 'powershell') }
)) {
    $profileToolCmd = Get-Command $profileTool.Name -CommandType Application -ErrorAction SilentlyContinue
    if (-not $profileToolCmd) {
        Write-Warning "$($profileTool.Name) not found. Skipping its setup."
        continue
    }
    $profileToolExe = $profileToolCmd.Source
    $profileCacheFile = Join-Path $profileCacheDir ("{0}_{1}.ps1" -f $profileTool.Name, (Get-Item $profileToolExe).LastWriteTimeUtc.Ticks)
    if (-not (Test-Path $profileCacheFile)) {
        $profileInitOutput = & $profileToolExe @($profileTool.InitArgs) | Out-String
        if ([string]::IsNullOrWhiteSpace($profileInitOutput)) {
            Write-Warning "$($profileTool.Name) init produced no output. Skipping its setup."
            continue
        }
        Set-Content -Path $profileCacheFile -Value $profileInitOutput -Encoding utf8NoBOM
        Get-ChildItem -Path $profileCacheDir -Filter "$($profileTool.Name)_*.ps1" |
            Where-Object FullName -ne $profileCacheFile |
            Remove-Item -Force -ErrorAction SilentlyContinue
    }
    . $profileCacheFile
}
Remove-Variable profileTool, profileToolCmd, profileToolExe, profileCacheFile, profileInitOutput -ErrorAction Ignore

# Codex can leave Win32 key reports enabled. Starship saves the command's
# status before running this hook, so the reset cannot hide a failed command.
function Invoke-Starship-PreCommand {
    if ($env:WT_SESSION -and $Host.UI.SupportsVirtualTerminal -and -not [Console]::IsOutputRedirected) {
        [Console]::Write("`e[?9001l")
    }
}

# Command-line editing and history predictions
try {
    Import-Module PSReadLine -ErrorAction Stop
} catch {
    Write-Warning "Failed to load PSReadLine: $($_.Exception.Message)"
}

# Custom modules
try {
    Import-Module PSFzf -ErrorAction Stop
} catch {
    Write-Warning "Failed to load PSFzf: $($_.Exception.Message)"
}

# Terminal-Icons costs ~370ms to import; defer it until the shell is idle so
# startup stays fast. Icons apply to output rendered after the import.
if (-not (Get-Module Terminal-Icons)) {
    if ($global:PowerShellProfileTerminalIconsSubscriptionId) {
        Unregister-Event -SubscriptionId $global:PowerShellProfileTerminalIconsSubscriptionId -ErrorAction SilentlyContinue
        $global:PowerShellProfileTerminalIconsSubscriptionId = $null
    }
    $terminalIconsIdleJob = Register-EngineEvent -SourceIdentifier PowerShell.OnIdle -Action {
        Unregister-Event -SubscriptionId $EventSubscriber.SubscriptionId
        if ($global:PowerShellProfileTerminalIconsSubscriptionId -eq $EventSubscriber.SubscriptionId) {
            $global:PowerShellProfileTerminalIconsSubscriptionId = $null
        }
        try {
            Import-Module Terminal-Icons -Global -ErrorAction Stop
        } catch {
            Write-Warning "Failed to load Terminal-Icons: $($_.Exception.Message)"
        }
    }
    $terminalIconsIdleSubscriber = Get-EventSubscriber -SourceIdentifier PowerShell.OnIdle |
        Where-Object Action -EQ $terminalIconsIdleJob |
        Select-Object -First 1
    $global:PowerShellProfileTerminalIconsSubscriptionId = $terminalIconsIdleSubscriber.SubscriptionId
    Remove-Variable terminalIconsIdleJob
    Remove-Variable terminalIconsIdleSubscriber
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
        Command                = $GruvboxHex.Aqua
        Parameter              = $GruvboxHex.Fg4
        String                 = $GruvboxHex.Green
        Variable               = $GruvboxHex.Purple
        Operator               = $GruvboxHex.Fg1
        Number                 = $GruvboxHex.Purple
        Member                 = $GruvboxHex.Fg1
        Keyword                = $GruvboxHex.Red
        Type                   = $GruvboxHex.Yellow
        Comment                = $GruvboxHex.Gray
        Default                = $GruvboxHex.Fg1
        Emphasis               = $GruvboxHex.Orange
        InlinePrediction       = $GruvboxHex.Gray
        ListPrediction         = $GruvboxHex.Fg4
        Selection              = $Gruvbox.Selection
        ListPredictionSelected = $Gruvbox.Selection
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
