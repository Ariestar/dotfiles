# ==============================================================================
# OSC 7 CWD Reporting for Terminals (Herdr, Windows Terminal, Ghostty, WezTerm)
# ==============================================================================
# T3 Code terminals set TERM_PROGRAM=t3code but do not parse OSC 7, so the
# sequence would be printed as literal noise on every prompt.
if ($env:TERM_PROGRAM -eq 't3code') { return }

if (-not $Global:_osc7_prompt_wrapped) {
    $Global:_orig_osc7_prompt = $function:prompt
    function Global:prompt {
        $p = ($PWD.Path -replace '\\', '/')
        if (-not $p.StartsWith('/')) { $p = "/$p" }
        [Console]::Out.Write("`e]7;file://localhost$p`e\")
        if ($Global:_orig_osc7_prompt) {
            & $Global:_orig_osc7_prompt
        } else {
            "PS $($executionContext.SessionState.Path.CurrentLocation)> "
        }
    }
    $Global:_osc7_prompt_wrapped = $true
}
