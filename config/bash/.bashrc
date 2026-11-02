# ~/.bashrc managed by dotfiles
# Shared Bash/Brush configuration for Windows Git Bash, brush, and bash.

if [ -z "$TERM" ] || [ "$TERM" = "dumb" ]; then
  export TERM="xterm-256color"
fi

export DOTFILES="${DOTFILES:-$HOME/dotfiles}"
export STARSHIP_USER="${STARSHIP_USER:-Ariestar}"
[ -d "$HOME/.local/bin" ] && export PATH="$HOME/.local/bin:$PATH"
[ -d "$HOME/.cargo/bin" ] && export PATH="$HOME/.cargo/bin:$PATH"

# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# ─── Chezmoi 跨 Shell 统一别名、补全与提示符集成（纯静态无管道加载）───
for _f in ~/.config/shell/*.sh; do
  [ -r "$_f" ] && source "$_f"
done
unset _f

# Atuin（仅在基于 GNU Readline 的 Git Bash 下加载；brush 使用 Rust Reedline，原生自带历史搜索与提示）
if [[ "$0" != *brush* ]] && command -v atuin >/dev/null 2>&1; then
  eval "$(command atuin init bash)"
fi

# >>> sivtr shell integration >>>
export SIVTR_TERMINAL_ID="${SIVTR_TERMINAL_ID:-$$}"
__sivtr_precmd() {
  local exit_status=$?
  if [[ -n "${SIVTR_PTY_PROXY:-}" ]]; then
    local hist_entry command_id="" command=""
    hist_entry="$(HISTTIMEFORMAT= history 1)"
    if [[ $hist_entry =~ ^[[:space:]]*([0-9]+)[[:space:]]+(.*)$ ]]; then
      command_id="${BASH_REMATCH[1]}"
      command="${BASH_REMATCH[2]}"
    fi
    local prompt="$PS1"
    if ((BASH_VERSINFO[0] > 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] >= 4))); then
      prompt="${PS1@P}"
    fi
    sivtr pty-proxy report --command-id "$command_id" --command "$command" --prompt "$prompt" --cwd "$PWD" --exit "$exit_status"
  fi
  return $exit_status
}
__sivtr_preexec() {
  [[ -n "${COMP_LINE:-}" ]] && return
  [[ "${__sivtr_armed:-0}" == 1 ]] || return
  __sivtr_armed=0
  printf '\033]133;C\033\\'
  [[ -n "${__sivtr_previous_debug_action:-}" ]] && eval "$__sivtr_previous_debug_action"
  return 0
}
__sivtr_prompt_ready() { __sivtr_armed=1; }
if [[ "$(declare -p PROMPT_COMMAND 2>/dev/null)" == "declare -a"* ]]; then
  if [[ " ${PROMPT_COMMAND[*]} " != *" __sivtr_precmd "* ]]; then
    PROMPT_COMMAND=(__sivtr_precmd "${PROMPT_COMMAND[@]}")
  fi
elif [[ -n "${PROMPT_COMMAND:-}" ]]; then
  case ";$PROMPT_COMMAND;" in
    *";__sivtr_precmd;"*) ;;
    *) PROMPT_COMMAND="__sivtr_precmd;$PROMPT_COMMAND" ;;
  esac
else
  PROMPT_COMMAND="__sivtr_precmd"
fi
if [[ -n "${SIVTR_PTY_PROXY:-}" ]]; then
  if [[ "$(declare -p PROMPT_COMMAND 2>/dev/null)" == "declare -a"* ]]; then
    PROMPT_COMMAND+=("__sivtr_prompt_ready")
  else
    PROMPT_COMMAND="${PROMPT_COMMAND};__sivtr_prompt_ready"
  fi
  __sivtr_previous_debug="$(trap -p DEBUG)"
  if [[ -n "$__sivtr_previous_debug" ]]; then
    __sivtr_previous_debug="${__sivtr_previous_debug#trap -- }"
    __sivtr_previous_debug="${__sivtr_previous_debug% DEBUG}"
    eval "__sivtr_previous_debug_action=${__sivtr_previous_debug}"
  fi
  trap '__sivtr_preexec' DEBUG
fi
if [[ "$0" != *brush* ]] && [[ -z "${SIVTR_PTY_PROXIED:-}" ]] && [[ $- == *i* ]] && [[ -z "${SIVTR_NO_PTY_PROXY:-}" ]] && command -v sivtr >/dev/null 2>&1; then
  exec sivtr pty-proxy run bash
fi
# <<< sivtr shell integration <<<
