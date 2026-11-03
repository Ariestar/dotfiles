# ==============================================================================
# Microsoft.PowerShell_profile.ps1 (dotfiles)
# ==============================================================================

# ═══ 基础环境 ═══
if (-not $env:DOTFILES) { $env:DOTFILES = Join-Path $HOME 'dotfiles' }

# UTF-8 输入输出（避免中文乱码）
$OutputEncoding = [Console]::OutputEncoding = [Console]::InputEncoding = [System.Text.UTF8Encoding]::new()

# ═══ Starship 提示符 ═══
# 非交互/重定向环境（脚本、agent）跳过，避免在 TERM=dumb 下报错。
if ((Get-Command starship -ErrorAction SilentlyContinue) -and -not [Console]::IsOutputRedirected -and $env:TERM -ne 'dumb') {
    Invoke-Expression (starship init powershell)
}

# ═══ PSReadLine（命令行体验）═══
if (-not [Console]::IsOutputRedirected) {
    Set-PSReadLineOption -PredictionSource History
    Set-PSReadLineOption -PredictionViewStyle ListView
    Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
    Set-PSReadLineKeyHandler -Key Tab -Function Complete
}

# ═══ 工具集成（未安装的自动跳过）═══
# zoxide: 智能目录跳转
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (zoxide init powershell | Out-String)
}
# atuin: 历史记录搜索
if (Get-Command atuin -ErrorAction SilentlyContinue) {
    Import-Module PSReadLine -ErrorAction SilentlyContinue
    $oldWarn = $WarningPreference
    $WarningPreference = 'SilentlyContinue'
    Invoke-Expression (atuin init powershell | Out-String)
    $WarningPreference = $oldWarn
}
# PSFzf: Ctrl+t 选文件 / Ctrl+r 搜历史
if (Get-Command Set-PsFzfOption -ErrorAction SilentlyContinue) {
    Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
}

# ═══ mise 跨 Shell 统一环境与任务 ═══
if (Get-Command mise -ErrorAction SilentlyContinue) {
    mise activate pwsh | Out-String | Invoke-Expression
}

# ═══ Chezmoi 跨 Shell 统一模块（别名、补全、OSC7、YY 跳转）═══
$shellModulesDir = Join-Path $HOME '.config\shell'
if (Test-Path $shellModulesDir) {
    Get-ChildItem -Path $shellModulesDir -Filter '*.ps1' | ForEach-Object { . $_.FullName }
}

function reload { . $PROFILE }
