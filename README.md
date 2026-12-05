# Dotfiles

跨平台配置文件管理仓库（Windows / macOS / Linux），由 [chezmoi](https://www.chezmoi.io/) 管理。
仓库是唯一事实源：修改 `home/` 下的源文件后运行 `chezmoi apply` 写入目标；
目标侧已有改动用 `chezmoi add <target>` 回收到仓库，再 `git add/commit/push`。

## 目录结构

```text
dotfiles/
├── .chezmoiroot               # 设置 home 为 target root
├── home/                      # Chezmoi 管理的目标用户家目录源文件
│   ├── dot_bashrc             #   ~/.bashrc (Brush / Bash)
│   ├── dot_config/            #   ~/.config/
│   │   ├── nushell/           #     Nushell 配置 (config.nu / env.nu)
│   │   ├── shell/             #     跨 Shell 统一模块 (aliases, carapace, osc7, yy, zoxide, atuin)
│   │   ├── atuin/             #     Shell 历史搜索
│   │   ├── mise/              #     mise 环境变量与工具定义
│   │   ├── nvim/              #     Neovim (LazyVim)
│   │   ├── yazi/              #     Yazi 文件管理器
│   │   ├── yasb/              #     Yasb 状态栏
│   │   └── starship.toml      #     Starship 提示符
│   ├── dot_claude/            #   ~/.claude (CLAUDE.md, RTK.md, settings.json)
│   ├── Documents/             #   PowerShell 7 及 5.1 Profile
│   ├── dot_glzr/              #   ~/.glzr/glazewm/config.yaml
│   └── AppData/               #   Windows 原生配置
│       ├── Roaming/           #     brush, herdr, rtk
│       └── Local/Packages/    #     Windows Terminal settings.json
├── agent/                     # AI agent 提示词
├── install.sh                 # chezmoi bootstrap 安装脚本
├── uninstall.sh               # chezmoi destroy 卸载脚本
└── Brewfile                   # macOS/Linux 软件包清单
```

## 安装

前置要求：Git。chezmoi 缺失时 install.sh 会自动安装
（Windows: scoop/winget；macOS/Linux: brew/官方脚本）。

```bash
cd dotfiles
./install.sh        # git-bash / bash 均可
```

install.sh 会：

1. 安装 chezmoi（如缺失）
2. 渲染 `~/.config/chezmoi/chezmoi.toml`（sourceDir 指向本仓库，由 `home/dot_config/chezmoi/chezmoi.toml.tmpl` 生成）
3. `chezmoi apply` 安装全部配置并执行 `chezmoi verify` 校验

## 安装目标

| 目标 | 来源 |
| --- | --- |
| `~/.config/{nushell,atuin,nvim,yazi,yasb,mise,shell}` | `home/dot_config/` |
| `~/.config/{starship.toml,starship_light.toml}` | `home/dot_config/` |
| `~/.config/git/attributes` | `home/dot_config/git/attributes` |
| `~/.bashrc` | `home/dot_bashrc` |
| `~/Documents/PowerShell/Microsoft.PowerShell_profile.ps1` | `home/Documents/PowerShell/` |
| `~/Documents/WindowsPowerShell/Microsoft.PowerShell_profile.ps1` | `home/Documents/WindowsPowerShell/` |
| `~/.glzr/glazewm/config.yaml` | `home/dot_glzr/glazewm/config.yaml` |
| `~/.config/chezmoi/chezmoi.toml` | `home/dot_config/chezmoi/chezmoi.toml.tmpl` |
| `~/.config/opencode/{opencode.json,AGENTS.md,plugins/}` | `home/dot_config/opencode/` |
| `~/.config/alma/mcp.json` | `home/dot_config/alma/mcp.json` |
| `~/.claude/{CLAUDE.md,RTK.md,settings.json}` | `home/dot_claude/` |
| `~/AppData/Roaming/rtk/{config.toml,filters.toml}` | `home/AppData/Roaming/rtk/` |
| `~/AppData/Local/Packages/Microsoft.WindowsTerminal_*/LocalState/settings.json` | `home/AppData/Local/Packages/` |

> `~/.t3` 是指向 Scoop persist 的 junction，chezmoi 无法穿透管理，故未纳管。

## 日常使用

- 修改配置：编辑本仓库 `home/` 下的源文件，然后 `chezmoi apply`
- 回收目标侧改动：`chezmoi add <target>` 或 `chezmoi re-add`
- 检查状态：`chezmoi diff` / `chezmoi status`
- 新机器安装：clone 仓库后运行 `./install.sh`
- 卸载：`./uninstall.sh`（`chezmoi destroy -f` 删除所有受管目标）
