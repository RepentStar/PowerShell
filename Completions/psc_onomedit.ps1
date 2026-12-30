# PSCompletions completion for onomedit
# 生成: onomedit completion psc
# 用法: 配合 PSCompletions 模块（候选带 tip 提示）。把本脚本存为独立文件后在
#       $PROFILE 中 . 加载，或按 PSCompletions 的做法放置为补全文件。

Register-ArgumentCompleter -CommandName onomedit, onomedit.exe, onomedit-cli, onomedit-cli.exe -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)

    # 已敲入的完成参数；不含正在补全的半截词，由 prevIdx 处理。
    $tokens = @($commandAst.CommandElements | ForEach-Object { $_.Extent.Text })
    # 值型选项判断：末位已是完成选项看末位；末位是正补的取值则看前一个。
    $prevIdx = if ($tokens.Count -gt 1 -and $tokens[-1] -eq $wordToComplete -and $wordToComplete -ne '') {
        $tokens.Count - 2
    } else {
        $tokens.Count - 1
    }
    $cmds = 'completion config gui help history preset rename restore version'.Split(' ')
    # 仅当 $tokens[1] 完整命中已知子命令才视为子命令；否则视为第一级补全——
    # CommandElements 会把正在补全的半截词也算作元素，直接取 $tokens[1] 会让
    # 一级子命令补全失效。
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

    $debugOpt = @{ name='--debug'; tip='启用调试日志' }

    # 子命令候选（带 tip）
    $commands = @(
        @{ name='completion'; tip='生成 shell 补全脚本' }
        @{ name='config'; tip='查看/设置配置' }
        @{ name='gui'; tip='启动图形界面' }
        @{ name='help'; tip='显示帮助信息' }
        @{ name='history'; tip='查看重命名日志' }
        @{ name='preset'; tip='管理自动规则预设与收藏' }
        @{ name='rename'; tip='编辑器模式批量重命名' }
        @{ name='restore'; tip='恢复重命名' }
        @{ name='version'; tip='版本信息' }
    )

    $builtinPresets = @('space_to_hyphen_lower lowercase_ext url_decode fullwidth_to_halfwidth normalize_whitespace mtime_date_prefix seq_suffix taken_at_prefix taken_at_daily_seq parent_prefix seq_prefix normalize_separators'.Split(' ') | ForEach-Object { @{ name=$_; tip='内置预设' } })

    # 值型选项 -> 取值候选（带 tip）
    $valueMap = @{
        '--path-type' = @(
            @{ name='full'; tip='相对当前位置的完整路径' },
            @{ name='name'; tip='完整文件名' },
            @{ name='stem'; tip='不含扩展名' },
            @{ name='ext'; tip='仅扩展名' }
        )
        '--sort-by' = @(
            @{ name='default'; tip='默认' },
            @{ name='name'; tip='名称' },
            @{ name='path'; tip='路径' },
            @{ name='mtime'; tip='修改时间' },
            @{ name='ctime'; tip='创建时间' },
            @{ name='size'; tip='大小' }
        )
        '--exclude' = @(
            @{ name='f'; tip='文件' },
            @{ name='file'; tip='文件' },
            @{ name='d'; tip='目录' },
            @{ name='dir'; tip='目录' },
            @{ name='l'; tip='链接' },
            @{ name='link'; tip='链接' },
            @{ name='r'; tip='只读' },
            @{ name='readonly'; tip='只读' },
            @{ name='h'; tip='隐藏' },
            @{ name='hidden'; tip='隐藏' },
            @{ name='s'; tip='系统' },
            @{ name='system'; tip='系统' }
        )
        '--preset' = $builtinPresets
    }

    # rename 子命令的选项候选（带 tip）；布尔选项与值型选项
    $renameOpts = @(
        @{ name='--dry-run'; tip='预览不执行' }
        @{ name='--no-editor'; tip='跳过编辑器直接重命名' }
        @{ name='--no-gitignore'; tip='包含 Git 忽略的路径' }
        @{ name='--absolute'; tip='使用绝对路径编辑（默认启用 full）' }
        @{ name='--multi-tab'; tip='多标签编辑器适配' }
        @{ name='--reverse'; tip='反转排序顺序' }
        @{ name='-r'; tip='递归匹配通配符' }
        @{ name='--recursive'; tip='递归匹配通配符' }
        @{ name='--timeout'; tip='编辑器等待超时（秒）' }
        @{ name='--depth'; tip='目录搜索深度（层级）' }
        @{ name='--sort-by'; tip='重命名顺序' }
        @{ name='--exclude'; tip='排除的类型' }
        @{ name='--path-type'; tip='路径类型' }
        @{ name='--preset'; tip='临时应用自动规则预设' }
        $debugOpt
    )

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
        if ($posArgs.Count -eq 1) {
            if ($wordToComplete.StartsWith('-')) {
                @($debugOpt) | Where-Object { $_.name.StartsWith($wordToComplete, [System.StringComparison]::OrdinalIgnoreCase) } |
                    ForEach-Object { [System.Management.Automation.CompletionResult]::new($_.name, $_.name, 'ParameterValue', $_.tip) }
            } else {
                'apply_rules auto_rules editor editor_alt editor_timeout enable_auto_rules enable_envvars exclude.dirs exclude.files exclude.hidden exclude.readonly exclude.symlinks exclude.system exit_after expand_subdirs language multi_tab open_editor path_type preview.diff preview.distance respect_gitignore safety.sanitize shell_props skip_confirmation sort_by sort_reverse subdirs_depth temp_dir version'.Split(' ') | Where-Object { $_.StartsWith($wordToComplete, [System.StringComparison]::OrdinalIgnoreCase) } |
                    ForEach-Object { [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_) }
            }
        } elseif ($posArgs.Count -eq 2 -and $posArgs[1] -eq 'language') {
            @(@{ name='zh-CN'; tip='简体中文' }, @{ name='en-US'; tip='English' }, $debugOpt) |
                Where-Object { $_.name.StartsWith($wordToComplete, [System.StringComparison]::OrdinalIgnoreCase) } |
                ForEach-Object { [System.Management.Automation.CompletionResult]::new($_.name, $_.name, 'ParameterValue', $_.tip) }
        } elseif ($wordToComplete.StartsWith('-')) {
            @($debugOpt) | Where-Object { $_.name.StartsWith($wordToComplete, [System.StringComparison]::OrdinalIgnoreCase) } |
                ForEach-Object { [System.Management.Automation.CompletionResult]::new($_.name, $_.name, 'ParameterValue', $_.tip) }
        }
        return
    }
    if (($cmd -eq 'rename' -or ($cmd -eq 'preset' -and $last -eq '--preset')) -and $valueMap.ContainsKey($last) -and -not $wordToComplete.StartsWith('-')) {
        $valueMap[$last] | Where-Object { $_.name.StartsWith($wordToComplete, [System.StringComparison]::OrdinalIgnoreCase) } |
            ForEach-Object { [System.Management.Automation.CompletionResult]::new($_.name, $_.name, 'ParameterValue', $_.tip) }
        return
    }

    $candidates = @()
    switch ($cmd) {
        ''           { $candidates = $commands + @($debugOpt) }
        'rename'     { $candidates = $renameOpts }
        'preset'     {
            if ($favorites) {
                $candidates = @($debugOpt)
                if ($posArgs.Count -eq 0) { $candidates += @{ name='list'; tip='列出预设' } }
            } elseif ($posArgs.Count -eq 0) {
                $candidates = @(
                    @{ name='list'; tip='列出预设' }
                    @{ name='show'; tip='查看预设详情' }
                    @{ name='apply'; tip='应用预设到配置' }
                    @{ name='save'; tip='保存当前规则为预设' }
                    @{ name='favorite'; tip='收藏或取消收藏预设' }
                    @{ name='delete'; tip='删除自定义预设' }
                    @{ name='import'; tip='从 JSON 文件导入预设' }
                    @{ name='export'; tip='导出预设到 JSON 文件' }
                    @{ name='rollback'; tip='回退到上一次预设备份' }
                    @{ name='--favorites'; tip='仅显示收藏预设' }
                    $debugOpt
                )
            } else {
                switch ($posArgs[0]) {
                    'list'     { $candidates = @(@{ name='--favorites'; tip='仅显示收藏预设' }, $debugOpt) }
                    'show'     { $candidates = $builtinPresets + @($debugOpt) }
                    'apply'    { $candidates = $builtinPresets + @(@{ name='--replace'; tip='替换现有自动规则' }, $debugOpt) }
                    'save'     {
                        $candidates = @(
                            @{ name='--description'; tip='预设说明' }
                            @{ name='--favorite'; tip='同时加入收藏' }
                            @{ name='--enabled-only'; tip='仅保存已启用的规则' }
                            @{ name='--overwrite'; tip='覆盖同名预设' }
                            $debugOpt
                        )
                    }
                    'favorite' { $candidates = $builtinPresets + @(@{ name='--off'; tip='取消收藏' }, $debugOpt) }
                    'delete'   { $candidates = @(@{ name='--yes'; tip='跳过删除确认' }, $debugOpt) }
                    'import'   { $candidates = @($debugOpt) }
                    'export'   { $candidates = @(@{ name='--preset'; tip='指定导出的预设' }, $debugOpt) }
                    'rollback' { $candidates = @(@{ name='--yes'; tip='跳过回退确认' }, $debugOpt) }
                    default    { $candidates = @($debugOpt) }
                }
            }
        }
        'restore'    { $candidates = @(@{ name='--all'; tip='恢复全部历史' }, @{ name='--partial'; tip='用编辑器筛选日志行' }, @{ name='--yes'; tip='跳过恢复确认' }, $debugOpt) }
        'history'    {
            if ($posArgs.Count -gt 0 -and $posArgs[0] -eq 'clear') {
                $candidates = @(@{ name='--yes'; tip='跳过清空确认' }, $debugOpt)
            } elseif ($posArgs.Count -eq 0) {
                $candidates = @(@{ name='--all'; tip='查看全部历史' }, @{ name='clear'; tip='清空历史' }, $debugOpt)
            } else {
                $candidates = @($debugOpt)
            }
        }
        'config'     {
            if ($posArgs.Count -eq 0) {
                $candidates = @(@{ name='set'; tip='设置配置项' }, @{ name='set-editor'; tip='设置编辑器' }, @{ name='reset'; tip='重置默认配置' }, $debugOpt)
            } elseif ($posArgs[0] -eq 'reset') {
                $candidates = @($debugOpt)
            }
        }
        'completion' {
            if ($posArgs.Count -eq 0) {
                $candidates = @(
                    @{ name='bash'; tip='生成 bash 补全' }
                    @{ name='zsh'; tip='生成 zsh 补全' }
                    @{ name='pwsh'; tip='生成 pwsh 补全' }
                    @{ name='fish'; tip='生成 fish 补全' }
                    @{ name='psc'; tip='生成 psc 补全' }
                    $debugOpt
                )
            } else {
                $candidates = @($debugOpt)
            }
        }
        'help'       {
            if ($posArgs.Count -eq 0) {
                $candidates = $commands + @($debugOpt)
            } else {
                $candidates = @($debugOpt)
            }
        }
        'gui'        { $candidates = @($debugOpt) }
        'version'    { $candidates = @($debugOpt) }
        default      { $candidates = @() }
    }

    $candidates | Where-Object { $_.name.StartsWith($wordToComplete, [System.StringComparison]::OrdinalIgnoreCase) } |
        ForEach-Object { [System.Management.Automation.CompletionResult]::new($_.name, $_.name, 'ParameterValue', $_.tip) }
}
