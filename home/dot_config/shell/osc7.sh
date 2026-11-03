# ==============================================================================
# OSC 7 CWD Reporting for Terminals (Herdr, Windows Terminal, Ghostty, WezTerm)
# ==============================================================================
__report_osc7_cwd() {
  local p="${PWD//\\//}"
  [[ "$p" != /* ]] && p="/$p"
  printf '\033]7;file://localhost%s\033\\' "$p"
}

if [[ ";$PROMPT_COMMAND;" != *";__report_osc7_cwd;"* ]]; then
  PROMPT_COMMAND="__report_osc7_cwd;${PROMPT_COMMAND:-}"
fi
