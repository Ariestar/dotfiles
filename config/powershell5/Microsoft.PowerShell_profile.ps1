# Microsoft.PowerShell_profile.ps1 (Windows PowerShell 5.1, dotfiles)
# 实际位置: D:\Coding\dotfiles\config\powershell5\Microsoft.PowerShell_profile.ps1
# 软链目标: ~\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1 -> 本文件

# ─── 统一深浅色联动 (Windows Terminal) ───
if ($env:WT_SESSION) {
    $appsTheme = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -ErrorAction SilentlyContinue).AppsUseLightTheme
    if (($env:WT_THEME -eq 'light') -or ($appsTheme -eq 1)) {
        $ESC = [char]27
        [Console]::Write("${ESC}]11;rgb:f6/f8/fa${ESC}\")
        [Console]::Write("${ESC}]10;rgb:1f/23/28${ESC}\")
        [Console]::Write("${ESC}]12;rgb:2f/6f/c4${ESC}\")
        [Console]::Write("${ESC}]4;0;rgb:38/3a/42;1;rgb:e4/56/49;2;rgb:50/a1/4f;3;rgb:c1/84/01;4;rgb:01/84/bc;5;rgb:a6/26/a4;6;rgb:09/97/b3;7;rgb:fa/fa/fa;8;rgb:4f/52/5e;9;rgb:e0/6c/75;10;rgb:98/c3/79;11;rgb:d1/9a/66;12;rgb:61/af/ef;13;rgb:c6/78/dd;14;rgb:56/b6/c2;15;rgb:ff/ff/ff${ESC}\")
    }
}

# ─── 加载 Chezmoi 跨 Shell 统一别名 ───
$shellModulesDir = Join-Path $HOME '.config\shell'
if (Test-Path $shellModulesDir) {
    Get-ChildItem -Path $shellModulesDir -Filter '*.ps1' | ForEach-Object { . $_.FullName }
}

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
            [Console]::Write([char]27 + "]133;C" + [char]27 + "\")
        }
        $rendered
    }
    $Global:_sivtr_prompt_wrapped = $true
}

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
