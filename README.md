# Dotfiles

跨平台配置文件管理仓库（Windows / macOS / Linux），由 [chezmoi](https://www.chezmoi.io/) 管理。
安装方式为符号链接：**改目标文件 = 改仓库**，修改后 `git add/commit/push` 即可同步。

## 目录结构

```text
dotfiles/
├── config/                    # 真实配置文件（chezmoi source）
│   ├── nushell/               #   Nushell 配置 (config.nu / env.nu)
│   ├── atuin/                 #   Shell 历史搜索
│   ├── nvim/                  #   Neovim (LazyVim)
│   ├── yazi/                  #   Yazi 文件管理器 (含 keymap.toml)
│   ├── yasb/                  #   Yasb 状态栏
│   ├── starship.toml          #   Starship 提示符
│   ├── starship_light.toml    #   Starship 亮色主题
│   ├── dotfiles.env           #   DOTFILES_ENABLE_* 功能开关
│   ├── bash/.bashrc
│   ├── powershell/            #   PowerShell 7 profile
│   ├── powershell5/           #   Windows PowerShell 5.1 profile
│   ├── glazewm/               #   GlazeWM 窗口管理器
│   └── git/attributes         #   Git 全局换行规则
├── dot_config/                # 安装层：symlink 模板 -> ~/.config/*
├── dot_glzr/                  # 安装层：~/.glzr/glazewm/config.yaml
├── Documents/                 # 安装层：~/Documents/PowerShell* profile
├── agent/                     # AI agent 提示词（不由 chezmoi 安装）
├── run_once_update-git-config.ps1  # 首装时设置 core.attributesFile
├── install.sh                 # chezmoi bootstrap 安装脚本
├── uninstall.sh               # chezmoi destroy 卸载脚本
└── .chezmoiignore             # 不参与安装的条目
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
2. 建立 `~/dotfiles` 软链（`$env:DOTFILES` 约定，env.nu / PS profile 依赖）
3. 写入 `~/.config/chezmoi/chezmoi.toml`（sourceDir 指向本仓库）
4. `chezmoi apply` 安装全部配置

## 安装目标

| 目标 | 来源 |
| --- | --- |
| `~/.config/{nushell,atuin,nvim,yazi,yasb}` | `config/` 对应目录 |
| `~/.config/{starship.toml,starship_light.toml,dotfiles.env}` | `config/` 对应文件 |
| `~/.config/git/attributes` | `config/git/attributes` |
| `~/.bashrc` | `config/bash/.bashrc` |
| `~/Documents/PowerShell/Microsoft.PowerShell_profile.ps1` | `config/powershell/` |
| `~/Documents/WindowsPowerShell/Microsoft.PowerShell_profile.ps1` | `config/powershell5/` |
| `~/.glzr/glazewm/config.yaml` | `config/glazewm/config.yaml` |

## 日常使用

- 修改配置：直接编辑 `config/` 下文件，改动即时生效，之后 git 提交
- 检查状态：`chezmoi diff` / `chezmoi status`
- 新机器安装：clone 仓库后运行 `./install.sh`
- 卸载：`./uninstall.sh`（`chezmoi destroy -f` 删除所有受管目标）
