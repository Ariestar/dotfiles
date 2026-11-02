# Yazi CWD sync wrapper for PowerShell 7 / Windows PowerShell
function global:yy {
    $tmp = [System.IO.Path]::GetTempFileName()
    try {
        yazi @args --cwd-file="$tmp"
        if (Test-Path $tmp) {
            $cwd = (Get-Content -Path $tmp -Raw).Trim()
            if ($cwd -and $cwd -ne $PWD.Path) {
                Set-Location -LiteralPath $cwd
            }
        }
    } finally {
        Remove-Item -Path $tmp -Force -ErrorAction SilentlyContinue
    }
}
