# ==============================================================================
# OSC 7 CWD Reporting for Terminals (Herdr, Windows Terminal, Ghostty, WezTerm)
# ==============================================================================
# T3 Code terminals (TERM_PROGRAM=t3code) do not parse OSC 7; skip them.
if [ "${TERM_PROGRAM:-}" = "t3code" ]; then
  return 0 2>/dev/null || exit 0
fi

__report_osc7_cwd() {
  local p="${PWD//\\//}"
  [[ "$p" != /* ]] && p="/$p"
  printf '\033]7;file://localhost%s\033\\' "$p"
}

if [[ ";$PROMPT_COMMAND;" != *";__report_osc7_cwd;"* ]]; then
  PROMPT_COMMAND="__report_osc7_cwd;${PROMPT_COMMAND:-}"
fi
