# ==============================================================================
# Carapace completion integration for PowerShell
# ==============================================================================
if (Get-Command carapace -ErrorAction SilentlyContinue) {
    carapace _carapace powershell | Out-String | Invoke-Expression
}
