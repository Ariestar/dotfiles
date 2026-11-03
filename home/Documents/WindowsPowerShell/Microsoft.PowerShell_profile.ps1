# Microsoft.PowerShell_profile.ps1 (Windows PowerShell 5.1, dotfiles)

# ─── 加载 Chezmoi 跨 Shell 统一别名与模块 ───
$shellModulesDir = Join-Path $HOME '.config\shell'
if (Test-Path $shellModulesDir) {
    Get-ChildItem -Path $shellModulesDir -Filter '*.ps1' | ForEach-Object { . $_.FullName }
}
