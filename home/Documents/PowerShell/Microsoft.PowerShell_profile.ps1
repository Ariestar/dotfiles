# ==============================================================================
# Microsoft.PowerShell_profile.ps1 (dotfiles)
# ==============================================================================

# ═══ UTF-8 编码 ═══
$OutputEncoding = [Console]::OutputEncoding = [Console]::InputEncoding = [System.Text.UTF8Encoding]::new()

# ═══ mise 跨 Shell 统一环境与变量 ═══
if (Get-Command mise -ErrorAction SilentlyContinue) {
    mise activate pwsh | Out-String | Invoke-Expression
}

# ═══ Starship 提示符 ═══
if ((Get-Command starship -ErrorAction SilentlyContinue) -and -not [Console]::IsOutputRedirected -and $env:TERM -ne 'dumb') {
    Invoke-Expression (starship init powershell)
}

# ═══ PSReadLine（命令行补全与历史）═══
if (-not [Console]::IsOutputRedirected) {
    Set-PSReadLineOption -PredictionSource History
    Set-PSReadLineOption -PredictionViewStyle ListView
    Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
    Set-PSReadLineKeyHandler -Key Tab -Function Complete
}

# ═══ Chezmoi 跨 Shell 统一模块（别名、补全、跳转、历史、OSC7）═══
$shellModulesDir = Join-Path $HOME '.config\shell'
if (Test-Path $shellModulesDir) {
    Get-ChildItem -Path $shellModulesDir -Filter '*.ps1' | ForEach-Object { . $_.FullName }
}

function reload { . $PROFILE }
