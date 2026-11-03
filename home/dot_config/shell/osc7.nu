# ==============================================================================
# OSC 7 CWD Reporting for Terminals (Herdr, Windows Terminal, Ghostty, WezTerm)
# ==============================================================================
let osc7_hook = {||
    let p = ($env.PWD | str replace --all '\' '/')
    let p = if ($p | str starts-with '/') { $p } else { $"/" + $p }
    print -n $"(char esc)]7;file://localhost($p)(char esc)\\"
}

$env.config = ($env.config? | default {} | merge {
    hooks: {
        pre_prompt: (($env.config?.hooks?.pre_prompt? | default []) | append $osc7_hook)
    }
})
