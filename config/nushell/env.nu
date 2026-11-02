# env.nu - Nushell 环境变量配置
# 位置: ~/.config/nushell/env.nu
# 此文件在 config.nu 和 login.nu 之前加载

# ═══════════════════════════════════════════════════════════════════════════════
# 环境变量
# ═══════════════════════════════════════════════════════════════════════════════

# 设置 XDG 目录（统一配置文件位置）
$env.XDG_CONFIG_HOME = ($nu.home-dir | path join ".config")
$env.XDG_DATA_HOME = ($nu.home-dir | path join ".local" "share")
$env.XDG_CACHE_HOME = ($nu.home-dir | path join ".cache")

# 编辑器设置
$env.EDITOR = "nvim"
$env.VISUAL = "nvim"

# 语言设置
$env.LANG = "en_US.UTF-8"

# YAZI 文件类型识别用的 file 命令（Linux 用系统 file，Windows 用 Git 附带的 file.exe）
if $nu.os-info.name == 'windows' {
    $env.YAZI_FILE_ONE = 'D:\Workspace\Apps\Scoop\apps\git\current\usr\bin\file.exe'
} else {
    $env.YAZI_FILE_ONE = 'file'
}

# Windows 系统命令路径及 Scoop 核心路径（避免子进程或终端未刷新环境变量时丢失 System32 / Starship 等）
if $nu.os-info.name == 'windows' {
    let scoop_root = ($env.SCOOP? | default 'D:\Workspace\Apps\Scoop')
    let base_paths = [
        $"($env.SystemRoot? | default 'C:\Windows')\\System32"
        $"($env.SystemRoot? | default 'C:\Windows')"
        $"($env.SystemRoot? | default 'C:\Windows')\\System32\\WindowsPowerShell\\v1.0"
        $"($scoop_root)\\shims"
        $"($scoop_root)\\apps\\starship\\current"
    ]
    let current_path = ($env.PATH? | default [])
    let current_path_list = (if ($current_path | describe) == 'string' {
        ($current_path | split row ';')
    } else {
        $current_path
    })
    $env.PATH = ($base_paths | append $current_path_list | uniq)
}

# Define DOTFILES path
$env.DOTFILES = (
    if ("~/dotfiles" | path expand | path exists) {
        ("~/dotfiles" | path expand)
    } else {
        ($nu.home-dir | path join "dotfiles")
    }
)
