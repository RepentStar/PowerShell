# PowerShell completion for onomedit
# 生成: onomedit completion pwsh
# 安装: 把下面内容写入 $PROFILE (或单独文件后在 profile 中 . 或 Import)

Register-ArgumentCompleter -Native -CommandName onomedit, onomedit.exe, onomedit-cli, onomedit-cli.exe -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)

    # 已敲入的参数（不含最后一个补全中的词）
    $tokens = @($commandAst.CommandElements | ForEach-Object { $_.Extent.Text })
    # 当前补全目标前一个参数（用于值型选项）
    $prevIdx = if ($tokens.Count -gt 1 -and $tokens[-1] -eq $wordToComplete -and $wordToComplete -ne '') {
        $tokens.Count - 2
    } else {
        $tokens.Count - 1
    }
    # 已知子命令；只有完整命中才视为子命令。否则视为第一级补全——CommandElements
    # 会把正在补全的半截词也算作元素，直接取 $tokens[1] 会让一级子命令补全失效。
    $cmds = 'completion config gui help history rename restore version'.Split(' ')
    $cmdIdx = 1
    while ($cmdIdx -le $prevIdx -and $tokens[$cmdIdx] -eq '--debug') {
        $cmdIdx++
    }
    $cmd = if ($cmdIdx -le $prevIdx -and $cmds -contains $tokens[$cmdIdx]) { $tokens[$cmdIdx] } else { '' }
    $posArgs = @()
    if ($cmd -ne '') {
        for ($i = $cmdIdx + 1; $i -le $prevIdx; $i++) {
            if ($tokens[$i] -ne '--debug') { $posArgs += $tokens[$i] }
        }
    }

    # 值型选项的取值
    $valueMap = @{
        '--path-type' = 'full','name','stem','ext'
        '--sort-by'   = 'default','name','path','mtime','ctime','size'
        '--exclude'   = 'f','file','d','dir','l','link','r','readonly','h','hidden','s','system'
    }

    $last = if ($prevIdx -ge 0) { $tokens[$prevIdx] } else { '' }
    if ($cmd -eq 'rename' -and -not $wordToComplete.StartsWith('-')) {
        for ($i = $prevIdx; $i -gt $cmdIdx; $i--) {
            if ($tokens[$i].StartsWith('-')) {
                if ($tokens[$i] -eq '--exclude') { $last = '--exclude' }
                break
            }
        }
    }
    if ($cmd -eq 'config' -and $posArgs.Count -gt 0 -and $posArgs[0] -eq 'set') {
        $configCandidates = @()
        if ($posArgs.Count -eq 1) {
            $configCandidates = 'apply_rules auto_rules editor editor_alt editor_timeout enable_auto_rules enable_envvars exclude.dirs exclude.files exclude.hidden exclude.readonly exclude.symlinks exclude.system exit_after expand_subdirs language multi_tab open_editor path_type preview.diff preview.distance respect_gitignore safety.sanitize shell_props skip_confirmation sort_by sort_reverse subdirs_depth temp_dir version'.Split(' ') + '--debug'
        } elseif ($posArgs.Count -eq 2 -and $posArgs[1] -eq 'language') {
            $configCandidates = 'zh-CN','en-US','--debug'
        } elseif ($wordToComplete.StartsWith('-')) {
            $configCandidates = @('--debug')
        }
        $configCandidates | Where-Object { $_ -like "$wordToComplete*" } |
            ForEach-Object { [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_) }
        return
    }
    if ($cmd -eq 'rename' -and $valueMap.ContainsKey($last) -and -not $wordToComplete.StartsWith('-')) {
        $valueMap[$last] | Where-Object { $_ -like "$wordToComplete*" } |
            ForEach-Object { [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_) }
        return
    }
  
    $candidates = @()
    switch ($cmd) {
        '' { $candidates = $cmds + '--debug' }
        'rename' {
            $candidates = '--dry-run','--no-editor','--no-gitignore','--absolute','--multi-tab','--reverse','-r','--recursive',
                '--timeout','--depth','--sort-by','--exclude','--path-type','--debug'
        }
        'restore' { $candidates = '--all','--partial','--yes','--debug' }
        'history' {
            if ($posArgs.Count -gt 0 -and $posArgs[0] -eq 'clear') { $candidates = '--yes','--debug' }
            elseif ($posArgs.Count -eq 0) { $candidates = '--all','clear','--debug' }
            else { $candidates = @('--debug') }
        }
        'config' {
            if ($posArgs.Count -eq 0) { $candidates = 'set','set-editor','reset','--debug' }
            elseif ($posArgs[0] -eq 'reset') { $candidates = @('--debug') }
        }
        'completion' {
            if ($posArgs.Count -eq 0) { $candidates = 'bash','zsh','pwsh','fish','psc','--debug' }
            else { $candidates = @('--debug') }
        }
        'help' {
            if ($posArgs.Count -eq 0) { $candidates = 'completion config gui help history rename restore version'.Split(' ') + '--debug' }
            else { $candidates = @('--debug') }
        }
        'gui'     { $candidates = @('--debug') }
        'version' { $candidates = @('--debug') }
        default   { $candidates = @() }
    }
  
    $candidates | Where-Object { $_ -like "$wordToComplete*" } |
        ForEach-Object { [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_) }
}
