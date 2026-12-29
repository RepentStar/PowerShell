# Custom pwsh config

## 克隆(pwsh)

`git clone https://github.com/RepentStar/PowerShell.git "$HOME\Documents\PowerShell"`

## Starship 配置

`starship.toml` 随本仓库同步。pwsh 启动时由 profile 自动设置 `STARSHIP_CONFIG` 指向仓库内的配置文件，无需额外操作。

cmd 不经过 pwsh profile，新机需执行一次用户级环境变量设置（在 pwsh 中运行，重开终端后生效）：

```powershell
setx STARSHIP_CONFIG "$HOME\Documents\PowerShell\starship.toml"
```

## 安装模块

```powershell
Install-Module -Name PSReadLine -Scope CurrentUser
Install-Module -Name Terminal-Icons -Scope CurrentUser
Install-Module -Name PSCompletions -Scope CurrentUser
Install-Module -Name PSFzf -Scope CurrentUser
```

## 依赖外部程序

| 程序 | 用途 |
| --- | --- |
| `starship` | 提示符 |
| `zoxide` | 目录跳转 |
| `fd`、`fzf` | PSFzf 文件选择和历史搜索 |
| `nvim` | `nv` 别名 |
| `bat` | 文件查看及参数补全 |
| `yazi` | `y` 目录跳转函数 |
| `onomedit` | 批量重命名及参数补全 |
| Visual Studio C++ 工作负载 | `Enter-DevEnv` |
| Windows 桌面版 Microsoft Office | `Convert-OfficeToPdf` |
| `nvidia-smi` | `Get-GpuUsage` 的 NVIDIA 整卡信息，可选 |

交互终端中的 PSReadLine 历史预测已启用。`Ctrl+T` 和 `Ctrl+R` 由 PSFzf 提供。

## 已验证环境

| 组件 | 版本 |
| --- | --- |
| PowerShell | 7.6.9 |
| PSReadLine | 2.4.5 |
| Terminal-Icons | 0.11.0 |
| PSFzf | 2.7.12 |
| PSCompletions | 8.0.6 |

## 自适应 `ls` 显示

`ls` 会先统计结果数量：不超过 20 项时使用详细表格，超过 20 项时使用紧凑的多列显示。
原生 `Get-ChildItem` 不受影响，仍可安全地把对象传入管道。

同时兼容常用的 Unix 风格参数：`-a`/`-All` 显示隐藏项，`-l` 强制详细列表，
`-al`/`-la` 显示包含隐藏项的详细列表，`-R` 递归列出，`-Bytes` 在详细列表中显示原始字节大小（默认按 1024 进制显示为 `B`/`K`/`M`/`G`/`T`）。

可以在配置中修改切换阈值：

```powershell
$global:AdaptiveLsCompactThreshold = 30
```
