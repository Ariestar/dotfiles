# ==============================================================================
# OSC 7 CWD Reporting for Terminals (Herdr, Windows Terminal, Ghostty, WezTerm)
# ==============================================================================
# T3 Code terminals (TERM_PROGRAM=t3code) do not parse OSC 7; skip them.
if ($env.TERM_PROGRAM? != "t3code") {
    let osc7_hook = {||
        let p = ($env.PWD | str replace --all '\' '/')
        let p = if ($p | str starts-with '/') { $p } else { $"/" + $p }
        print -n $"\e]7;file://localhost($p)\e\\"
    }

    $env.config = ($env.config? | default {} | merge {
        hooks: {
            pre_prompt: (($env.config?.hooks?.pre_prompt? | default []) | append $osc7_hook)
        }
    })
}
