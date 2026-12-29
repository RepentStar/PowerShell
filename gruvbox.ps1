# Gruvbox Soft (dark) 输出配色，与 starship.toml / nvim gruvbox 同源
# 提供 $GruvboxHex（十六进制，供 PSReadLine 等接受 hex 的接口）
# 和 $Gruvbox（ANSI 转义串，供 Write-Host 拼接），并设置 $PSStyle

$global:GruvboxHex = @{
    Bg0    = '#32302f'; Bg1 = '#3c3836'; Bg2 = '#504945'; Bg3 = '#665c54'; Bg4 = '#7c6f64'
    Fg0    = '#fbf1c7'; Fg1 = '#ebdbb2'; Fg2 = '#d5c4a1'; Fg3 = '#bdae93'; Fg4 = '#a89984'
    Gray   = '#928374'
    Red    = '#fb4934'; Green  = '#b8bb26'; Yellow = '#fabd2f'; Blue   = '#83a598'
    Purple = '#d3869b'; Aqua   = '#8ec07c'; Orange = '#fe8019'
}

$global:Gruvbox = @{ Reset = "`e[0m"; Bold = "`e[1m" }
foreach ($name in $global:GruvboxHex.Keys) {
    $hex = $global:GruvboxHex[$name].TrimStart('#')
    $r = [Convert]::ToInt32($hex.Substring(0, 2), 16)
    $g = [Convert]::ToInt32($hex.Substring(2, 2), 16)
    $b = [Convert]::ToInt32($hex.Substring(4, 2), 16)
    $global:Gruvbox[$name] = "`e[38;2;$r;$g;${b}m"
}
$global:Gruvbox.Selection = "`e[48;2;80;73;69m"

$PSStyle.OutputRendering = 'Ansi'

# 表格头（Mode / LastWriteTime / Length / Name）退为灰色，分组标题用水色
$PSStyle.Formatting.TableHeader = $Gruvbox.Gray + $Gruvbox.Bold
$PSStyle.Formatting.FormatAccent = $Gruvbox.Aqua + $Gruvbox.Bold
$PSStyle.Formatting.ErrorAccent = $Gruvbox.Red
$PSStyle.Formatting.Error = $Gruvbox.Red
$PSStyle.Formatting.Warning = $Gruvbox.Yellow
$PSStyle.Formatting.Verbose = $Gruvbox.Gray
$PSStyle.Formatting.Debug = $Gruvbox.Purple
$PSStyle.Progress.Style = $Gruvbox.Blue

# 文件系统着色（Get-ChildItem 无 Terminal-Icons 时生效）
$PSStyle.FileInfo.Directory = $Gruvbox.Blue + $Gruvbox.Bold
$PSStyle.FileInfo.SymbolicLink = $Gruvbox.Purple
$PSStyle.FileInfo.Executable = $Gruvbox.Green + $Gruvbox.Bold

$extensionColors = @{
    Red    = '.zip', '.7z', '.rar', '.tar', '.gz', '.xz', '.bz2', '.jar'
    Green  = '.ps1', '.psm1', '.psd1', '.sh', '.bash', '.zsh'
    Yellow = '.json', '.toml', '.yaml', '.yml', '.ini', '.cfg', '.conf'
    Orange = '.rs'
    Purple = '.png', '.jpg', '.jpeg', '.gif', '.svg', '.webp', '.ico', '.mp4', '.mkv', '.mp3', '.flac'
    Aqua   = '.md', '.txt', '.rst', '.pdf', '.doc', '.docx', '.xls', '.xlsx', '.ppt', '.pptx'
}
foreach ($color in $extensionColors.Keys) {
    foreach ($ext in $extensionColors[$color]) {
        $PSStyle.FileInfo.Extension[$ext] = $Gruvbox[$color]
    }
}
Remove-Variable extensionColors, color, ext, name, hex, r, g, b -ErrorAction Ignore