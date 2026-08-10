# ==============================================================================
# Microsoft.PowerShell_profile.ps1 (dotfiles)
# 实际位置:  chezmoi 源目录 Documents\PowerShell\Microsoft.PowerShell_profile.ps1
# 符号链接:  ~\Documents\PowerShell\Microsoft.PowerShell_profile.ps1 -> 本文件
# 功能开关:  ~\.config\dotfiles.env (DOTFILES_ENABLE_*)
# ==============================================================================

# ═══ 基础环境 ═══
$env:DOTFILES = Join-Path $HOME 'dotfiles'

# UTF-8 输入输出（避免中文乱码）
$OutputEncoding = [Console]::OutputEncoding = [Console]::InputEncoding = [System.Text.UTF8Encoding]::new()

# 读取 dotfiles.env 里的功能开关 (DOTFILES_ENABLE_*)
function Update-DotfilesEnv {
    $envFile = Join-Path $env:USERPROFILE '.config\dotfiles.env'
    if (Test-Path $envFile) {
        Get-Content $envFile | ForEach-Object {
            if ($_ -match '^\s*([A-Za-z_][A-Za-z0-9_]*)=(.*)\s*$') {
                Set-Item -Path "Env:$($matches[1])" -Value $matches[2] -ErrorAction SilentlyContinue
            }
        }
    }
}
Update-DotfilesEnv

# ═══ 深浅色联动 (Windows Terminal) ═══
# WT 不保证设置 WT_THEME (实测 1.24 在 theme=system 下为空)，直接读系统深浅色
# (注册表 AppsUseLightTheme)，仅当在 WT 内 (WT_SESSION) 生效。
# 浅色模式: 用 starship 浅色配置 + OSC 10/11/12 画布色 + OSC 4 改 ANSI 调色板。
if (-not [Console]::IsOutputRedirected -and $env:WT_SESSION) {
    $appsTheme = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -ErrorAction SilentlyContinue).AppsUseLightTheme
    if (($env:WT_THEME -eq 'light') -or ($appsTheme -eq 1)) {
        $env:STARSHIP_CONFIG = "$env:USERPROFILE\.config\starship_light.toml"
        [Console]::Write("`e]11;rgb:f6/f8/fa`e\")   # 背景
        [Console]::Write("`e]10;rgb:1f/23/28`e\")   # 前景
        [Console]::Write("`e]12;rgb:2f/6f/c4`e\")   # 光标
        # ANSI 16 色调色板 (One Half Light)
        [Console]::Write("`e]4;0;rgb:38/3a/42;1;rgb:e4/56/49;2;rgb:50/a1/4f;3;rgb:c1/84/01;4;rgb:01/84/bc;5;rgb:a6/26/a4;6;rgb:09/97/b3;7;rgb:fa/fa/fa;8;rgb:4f/52/5e;9;rgb:e0/6c/75;10;rgb:98/c3/79;11;rgb:d1/9a/66;12;rgb:61/af/ef;13;rgb:c6/78/dd;14;rgb:56/b6/c2;15;rgb:ff/ff/ff`e\")
    }
}

# ═══ Starship 提示符 ═══
# 与 nushell 共用 ~/.config/starship.toml。
# 注意: 必须在 sivtr 的 prompt 包装之前加载，否则 sivtr 会顶掉 starship 的 prompt。
# 非交互/重定向环境（脚本、agent）跳过，避免在 TERM=dumb 下报错。
if ((Get-Command starship -ErrorAction SilentlyContinue) -and -not [Console]::IsOutputRedirected -and $env:TERM -ne 'dumb') {
    Invoke-Expression (starship init powershell)
}

# ═══ PSReadLine（命令行体验）═══
if ($env:DOTFILES_ENABLE_PSREADLINE -eq 'true' -and -not [Console]::IsOutputRedirected) {
    Set-PSReadLineOption -PredictionSource History
    Set-PSReadLineOption -PredictionViewStyle ListView
    Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
    Set-PSReadLineKeyHandler -Key Tab -Function Complete
}

# ═══ 工具集成（未安装的自动跳过）═══
# zoxide: 智能 cd（cd 记住常去目录）
if ($env:DOTFILES_ENABLE_ZOXIDE -eq 'true' -and (Get-Command zoxide -ErrorAction SilentlyContinue)) {
    Invoke-Expression (zoxide init powershell | Out-String)
}
# atuin: 历史记录搜索（需 PSReadLine，先确保加载；atuin 自身导入时会刷一遍
# "module already loaded" 内部警告，属于已知噪音，这里压掉）
if ($env:DOTFILES_ENABLE_ATUIN -eq 'true' -and (Get-Command atuin -ErrorAction SilentlyContinue)) {
    Import-Module PSReadLine -ErrorAction SilentlyContinue
    $oldWarn = $WarningPreference
    $WarningPreference = 'SilentlyContinue'
    Invoke-Expression (atuin init powershell | Out-String)
    $WarningPreference = $oldWarn
}
# posh-git: git 状态提示（需 Install-Module posh-git）
if ($env:DOTFILES_ENABLE_POSH_GIT -eq 'true') {
    Import-Module posh-git -ErrorAction SilentlyContinue
}
# PSFzf: Ctrl+t 选文件 / Ctrl+r 搜历史（需 Install-Module PSFzf）
if ($env:DOTFILES_ENABLE_PSFZF -eq 'true') {
    Import-Module PSFzf -ErrorAction SilentlyContinue
    if (Get-Command Set-PsFzfOption -ErrorAction SilentlyContinue) {
        Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
    }
}

# ═══ mise 跨 Shell 统一环境与任务 ═══
if (Get-Command mise -ErrorAction SilentlyContinue) {
    mise activate pwsh | Out-String | Invoke-Expression
}

# ═══ Chezmoi 跨 Shell 统一别名与包装函数（源头: .chezmoidata.yaml）═══
$shellModulesDir = Join-Path $HOME '.config\shell'
if (Test-Path $shellModulesDir) {
    Get-ChildItem -Path $shellModulesDir -Filter '*.ps1' | ForEach-Object { . $_.FullName }
}
function reload { . $PROFILE }

# ═══ sivtr shell integration（原 Documents 配置原样保留）═══
$env:SIVTR_TERMINAL_ID = "$PID"
if (-not $Global:_sivtr_prompt_wrapped) {
    $Global:_sivtr_orig_prompt = $function:prompt
    function Global:prompt {
        $rendered = if ($Global:_sivtr_orig_prompt) {
            & $Global:_sivtr_orig_prompt
        } else {
            "PS $($executionContext.SessionState.Path.CurrentLocation)> "
        }
        try {
            $last = Get-History -Count 1 -ErrorAction SilentlyContinue
            if ($Global:_sivtr_next_command_cwd) {
                $env:SIVTR_COMMAND_CWD = [string]$Global:_sivtr_next_command_cwd
            } else {
                Remove-Item Env:SIVTR_COMMAND_CWD -ErrorAction SilentlyContinue
            }
            if ($last) {
                $env:SIVTR_LAST_COMMAND = [string]$last.CommandLine
                $env:SIVTR_LAST_COMMAND_ID = [string]$last.Id
                $env:SIVTR_COMMAND_ENDED_AT = $last.EndExecutionTime.ToUniversalTime().ToString("o")
                if ($last.Duration) {
                    $env:SIVTR_COMMAND_DURATION_MS = [string][int64]$last.Duration.TotalMilliseconds
                } else {
                    Remove-Item Env:SIVTR_COMMAND_DURATION_MS -ErrorAction SilentlyContinue
                }
            }
            if ($null -ne $LASTEXITCODE) {
                $env:SIVTR_LAST_EXIT_CODE = [string]$LASTEXITCODE
            } else {
                Remove-Item Env:SIVTR_LAST_EXIT_CODE -ErrorAction SilentlyContinue
            }
            $env:SIVTR_LAST_PROMPT = [string]$rendered
            sivtr flush
            $Global:_sivtr_next_command_cwd = [string](Get-Location)
        } catch {}
        $rendered
    }
    $Global:_sivtr_prompt_wrapped = $true
}
# <<< sivtr shell integration <<<

# >>> sivtr shell integration >>>
if (-not $env:SIVTR_TERMINAL_ID) { $env:SIVTR_TERMINAL_ID = "$PID" }
if (-not $Global:_sivtr_prompt_wrapped) {
    $Global:_sivtr_orig_prompt = $function:prompt
    function Global:prompt {
        $rendered = if ($Global:_sivtr_orig_prompt) {
            & $Global:_sivtr_orig_prompt
        } else {
            "PS $($executionContext.SessionState.Path.CurrentLocation)> "
        }
        if ($env:SIVTR_PTY_PROXY) {
            $last = Get-History -Count 1 -ErrorAction SilentlyContinue
            if ($last) {
                $code = if ($null -ne $LASTEXITCODE) { $LASTEXITCODE } else { 0 }
                sivtr pty-proxy report --command-id "$($last.Id)" --command "$($last.CommandLine)" --prompt "$rendered" --cwd "$($PWD.Path)" --exit $code --echoed-input
            }
            # PowerShell has no pre-exec hook, so the block can only open here;
            # `--echoed-input` tells the proxy the echoed input comes first.
            [Console]::Write([char]27 + "]133;C" + [char]27 + "\")
        }
        $rendered
    }
    $Global:_sivtr_prompt_wrapped = $true
}
# Profiles also run before scripts and commands. Do not replace that invocation
# with a fresh REPL; recognize PowerShell's case-insensitive option prefixes.
$sivtrNonInteractive = [Environment]::GetCommandLineArgs() | Where-Object {
    $option = $_ -replace '^[-/]', ''
    $_ -match '^[-/](c|f|e|noni)' -and (
        'Command' -like "$option*" -or 'CommandWithArgs' -like "$option*" -or
        'File' -like "$option*" -or 'EncodedCommand' -like "$option*" -or
        'NonInteractive' -like "$option*" -or $option -in 'ec', 'cwa'
    )
}
if (-not $sivtrNonInteractive -and -not $env:SIVTR_PTY_PROXIED -and -not $env:SIVTR_NO_PTY_PROXY -and (Get-Command sivtr -ErrorAction SilentlyContinue)) {
    $sivtrExe = if ($PSVersionTable.PSEdition -eq 'Core') { 'pwsh' } else { 'powershell' }
    sivtr pty-proxy run $sivtrExe
    exit $LASTEXITCODE
}
# <<< sivtr shell integration <<<


