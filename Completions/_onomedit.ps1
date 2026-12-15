# PowerShell completion for onomedit
# 生成: onomedit completion pwsh
# 安装: 把下面内容写入 $PROFILE (或单独文件后在 profile 中 . 或 Import)

Register-ArgumentCompleter -Native -CommandName onomedit, onomedit.exe, onomedit-cli, onomedit-cli.exe -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)

    # 已敲入的参数（不含最后一个补全中的词）
    $tokens = $commandAst.CommandElements | ForEach-Object { $_.Extent.Text }
    # 已知子命令；只有完整命中才视为子命令。否则视为第一级补全——CommandElements
    # 会把正在补全的半截词也算作元素，直接取 $tokens[1] 会让一级子命令补全失效。
    $cmds = 'completion config gui help history rename restore version'.Split(' ')
    $cmd = if ($tokens.Count -gt 1 -and $cmds -contains $tokens[1]) { $tokens[1] } else { '' }

    # 值型选项的取值
    $valueMap = @{
        '--path-type' = 'full','name','stem','ext'
        '--sort-by'   = 'default','name','path','mtime','ctime','size'
        '--exclude'   = 'f','file','d','dir','l','link','r','readonly','h','hidden','s','system'
    }

      # 当前补全目标前一个参数（用于值型选项）
      $prevIdx = if ($tokens.Count -gt 1 -and $tokens[-1] -eq $wordToComplete -and $wordToComplete -ne '') {
          $tokens.Count - 2
      } else {
          $tokens.Count - 1
      }
      $last = if ($prevIdx -ge 0) { $tokens[$prevIdx] } else { '' }
      for ($i = $prevIdx; $i -gt 1; $i--) {
          if ($tokens[$i].StartsWith('-')) {
              if ($tokens[$i] -eq '--exclude') { $last = '--exclude' }
              break
          }
      }
      if ($cmd -eq 'config' -and $tokens.Count -gt 2 -and $tokens[2] -eq 'set') {
          'apply_rules auto_rules editor editor_alt editor_timeout enable_auto_rules enable_envvars exclude.dirs exclude.files exclude.hidden exclude.readonly exclude.symlinks exclude.system exit_after expand_subdirs language multi_tab open_editor path_type preview.diff preview.distance respect_gitignore safety.sanitize shell_props skip_confirmation sort_by sort_reverse subdirs_depth temp_dir version'.Split(' ') | Where-Object { $_ -like "$wordToComplete*" } |
              ForEach-Object { [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_) }
          return
      }
      if ($valueMap.ContainsKey($last)) {
          $valueMap[$last] | Where-Object { $_ -like "$wordToComplete*" } |
              ForEach-Object { [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_) }
          return
      }
  
      $candidates = @()
      switch ($cmd) {
          '' { $candidates = $cmds }
          'rename' {
            $candidates = '--dry-run','--no-editor','--no-gitignore','--absolute','--multi-tab','--reverse','-r','--recursive',
                  '--timeout','--depth','--sort-by','--exclude','--path-type'
          }
          'restore' { $candidates = '--all','--partial','--yes' }
          'history' {
              if ($tokens.Count -gt 2 -and $tokens[2] -eq 'clear') { $candidates = '--yes' }
              else { $candidates = '--all','clear' }
          }
          'config'  { $candidates = 'set','set-editor','reset' }
          'completion' { $candidates = 'bash','zsh','pwsh','fish','psc' }
          'help'    { $candidates = 'completion config gui help history rename restore version'.Split(' ') }
          default   { $candidates = @() }
      }
  
      $candidates | Where-Object { $_ -like "$wordToComplete*" } |
          ForEach-Object { [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_) }
}
