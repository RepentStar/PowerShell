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
    $cmds = 'completion config gui help history preset rename restore version'.Split(' ')
    $cmdIdx = 1
    while ($cmdIdx -le $prevIdx -and $tokens[$cmdIdx] -eq '--debug') {
        $cmdIdx++
    }
    $cmd = if ($cmdIdx -le $prevIdx -and $cmds -contains $tokens[$cmdIdx]) { $tokens[$cmdIdx] } else { '' }
    $posArgs = @()
    $favorites = $false
    if ($cmd -ne '') {
        for ($i = $cmdIdx + 1; $i -le $prevIdx; $i++) {
            if ($tokens[$i] -eq '--debug') { continue }
            if ($cmd -eq 'preset' -and $tokens[$i] -eq '--favorites') { $favorites = $true; continue }
            $posArgs += $tokens[$i]
        }
    }

    # 值型选项的取值
    $valueMap = @{
        '--path-type' = 'full','name','stem','ext'
        '--sort-by'   = 'default','name','path','mtime','ctime','size'
        '--exclude'   = 'f','file','d','dir','l','link','r','readonly','h','hidden','s','system'
        '--preset'    = 'space_to_hyphen_lower lowercase_ext url_decode fullwidth_to_halfwidth normalize_whitespace mtime_date_prefix seq_suffix taken_at_prefix taken_at_daily_seq parent_prefix seq_prefix normalize_separators'.Split(' ')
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
        $configCandidates | Where-Object { $_.StartsWith($wordToComplete, [System.StringComparison]::OrdinalIgnoreCase) } |
            ForEach-Object { [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_) }
        return
    }
    if (($cmd -eq 'rename' -or ($cmd -eq 'preset' -and $last -eq '--preset')) -and $valueMap.ContainsKey($last) -and -not $wordToComplete.StartsWith('-')) {
        $valueMap[$last] | Where-Object { $_.StartsWith($wordToComplete, [System.StringComparison]::OrdinalIgnoreCase) } |
            ForEach-Object { [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_) }
        return
    }
  
    $candidates = @()
    switch ($cmd) {
        '' { $candidates = $cmds + '--debug' }
        'rename' {
            $candidates = '--dry-run','--no-editor','--no-gitignore','--absolute','--multi-tab','--reverse','-r','--recursive',
                '--timeout','--depth','--sort-by','--exclude','--path-type','--preset','--debug'
        }
        'preset' {
            if ($favorites) {
                $candidates = @('--debug')
                if ($posArgs.Count -eq 0) { $candidates += 'list' }
            } elseif ($posArgs.Count -eq 0) {
                $candidates = 'list','show','apply','save','favorite','delete','import','export','rollback','--favorites','--debug'
            } else {
                switch ($posArgs[0]) {
                    'list'     { $candidates = '--favorites','--debug' }
                    'show'     { $candidates = 'space_to_hyphen_lower lowercase_ext url_decode fullwidth_to_halfwidth normalize_whitespace mtime_date_prefix seq_suffix taken_at_prefix taken_at_daily_seq parent_prefix seq_prefix normalize_separators'.Split(' ') + @('--debug') }
                    'apply'    { $candidates = 'space_to_hyphen_lower lowercase_ext url_decode fullwidth_to_halfwidth normalize_whitespace mtime_date_prefix seq_suffix taken_at_prefix taken_at_daily_seq parent_prefix seq_prefix normalize_separators'.Split(' ') + @('--replace','--debug') }
                    'save'     { $candidates = '--description','--favorite','--enabled-only','--overwrite','--debug' }
                    'favorite' { $candidates = 'space_to_hyphen_lower lowercase_ext url_decode fullwidth_to_halfwidth normalize_whitespace mtime_date_prefix seq_suffix taken_at_prefix taken_at_daily_seq parent_prefix seq_prefix normalize_separators'.Split(' ') + @('--off','--debug') }
                    'delete'   { $candidates = '--yes','--debug' }
                    'import'   { $candidates = @('--debug') }
                    'export'   { $candidates = '--preset','--debug' }
                    'rollback' { $candidates = '--yes','--debug' }
                    default    { $candidates = @('--debug') }
                }
            }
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
            if ($posArgs.Count -eq 0) { $candidates = 'completion config gui help history preset rename restore version'.Split(' ') + '--debug' }
            else { $candidates = @('--debug') }
        }
        'gui'     { $candidates = @('--debug') }
        'version' { $candidates = @('--debug') }
        default   { $candidates = @() }
    }
  
    $candidates | Where-Object { $_.StartsWith($wordToComplete, [System.StringComparison]::OrdinalIgnoreCase) } |
        ForEach-Object { [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_) }
}
