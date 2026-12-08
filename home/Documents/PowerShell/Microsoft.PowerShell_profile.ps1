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

# >>> magpie agy >>>
function agy {
    $real = Get-Command agy -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $real) { Write-Error 'agy is not installed'; return }
    $start = @{}
    if (Test-Path -LiteralPath 'D:\Workspace\Apps\Scoop\apps\magpie-ai\current\magpie.exe') {
        & 'D:\Workspace\Apps\Scoop\apps\magpie-ai\current\magpie.exe' agy env | ForEach-Object { $k, $v = "$_" -split '=', 2; if ($v) { $start[$k] = $v } }
    }
    if (-not $start.model -or @($args | Where-Object { "$_" -match '^--?(remote-control)(=|$)|^remote-control$' }).Count) { & $real @args; return }
    $was = $env:GEMINI_API_KEY, $env:GOOGLE_GEMINI_BASE_URL
    $env:GEMINI_API_KEY = $start.GEMINI_API_KEY; $env:GOOGLE_GEMINI_BASE_URL = $start.GOOGLE_GEMINI_BASE_URL
    try {
        if (@($args | Where-Object { "$_" -match '^--?model(=|$)' }).Count) { & $real --settings $start.settings @args } else { & $real --settings $start.settings --model $start.model @args }
    } finally { $env:GEMINI_API_KEY = $was[0]; $env:GOOGLE_GEMINI_BASE_URL = $was[1] }
}
# <<< magpie agy <<<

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

