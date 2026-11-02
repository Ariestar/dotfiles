# ~/.bashrc managed by dotfiles
# Shared Bash/Brush configuration for Windows Git Bash, brush, and bash.

# 确保在 Windows Terminal / 原生控制台下具备现代终端能力，防止 Starship 和 Reedline 判定为 dumb 终端而禁用提示符与行输入
if [ -z "$TERM" ] || [ "$TERM" = "dumb" ]; then
  export TERM="xterm-256color"
fi

export DOTFILES="${DOTFILES:-$HOME/dotfiles}"
# Prefer local bin paths when they exist.
# Keep this POSIX-simple so both bash and brush can parse it.
[ -d "$HOME/.local/bin" ] && export PATH="$HOME/.local/bin:$PATH"
[ -d "$HOME/.cargo/bin" ] && export PATH="$HOME/.cargo/bin:$PATH"
# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# ─── Chezmoi 跨 Shell 统一别名与包装函数（源头: .chezmoidata.yaml）───
for _f in ~/.config/shell/*.sh; do
  [ -r "$_f" ] && source "$_f"
done
unset _f
# Integrations
if command -v starship >/dev/null 2>&1; then
  case "$0" in
    *brush*)
      eval "$(command starship init bash --print-full-init | sed -E 's|/[a-zA-Z]/[^ ]*starship\.exe|starship|g')"
      ;;
    *)
      eval "$(command starship init bash)"
      ;;
  esac
fi
command -v zoxide >/dev/null 2>&1 && eval "$(command zoxide init bash)"

# Atuin 完整全功能集成（兼容 brush 与 Git Bash）
if command -v atuin >/dev/null 2>&1; then
  case "$0" in
    *brush*)
      bind() {
        if [[ "$1" == "-v" ]]; then
          printf 'set keymap emacs\n'
        else
          builtin bind "$@"
        fi
      }
      stty() { command stty "$@" 2>/dev/null || true; }
      ;;
  esac
  eval "$(command atuin init bash)"
fi

# mise 跨 Shell 统一环境与任务
command -v mise >/dev/null 2>&1 && eval "$(command mise activate bash | tr -d '\r' | sed 's/export -a/declare -a/')"

# carapace 跨 Shell 统一富文本智能补全
command -v carapace >/dev/null 2>&1 && eval "$(command carapace _carapace bash | tr -d '\r')"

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
    # `${PS1@P}` needs bash 4.4; older bash reports a bad substitution on every
    # prompt, so it falls back to the unexpanded prompt instead.
    local prompt="$PS1"
    if ((BASH_VERSINFO[0] > 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] >= 4))); then
      prompt="${PS1@P}"
    fi
    sivtr pty-proxy report --command-id "$command_id" --command "$command" --prompt "$prompt" --cwd "$PWD" --exit "$exit_status"
  fi
  return $exit_status
}
# Marks where a command's output starts. `PS0` would do this directly but only
# exists from bash 4.4, and macOS still ships 3.2, so the DEBUG trap does it:
# it fires before every simple command, armed once the prompt has finished and
# cleared by the first command it sees, which is the user's own line.
__sivtr_preexec() {
  [[ -n "${COMP_LINE:-}" ]] && return
  [[ "${__sivtr_armed:-0}" == 1 ]] || return
  __sivtr_armed=0
  printf '\033]133;C\033\\'
  # Whatever pre-exec handler was already installed still runs.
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
# Arm the trap from the last thing the prompt runs, so the first command it
# sees is the user's own. Only inside the proxy: with no consumer the marker is
# noise, and the `report` call above is what closes the block.
if [[ -n "${SIVTR_PTY_PROXY:-}" ]]; then
  if [[ "$(declare -p PROMPT_COMMAND 2>/dev/null)" == "declare -a"* ]]; then
    PROMPT_COMMAND+=("__sivtr_prompt_ready")
  else
    PROMPT_COMMAND="${PROMPT_COMMAND};__sivtr_prompt_ready"
  fi
  # Keep whatever pre-exec handler is already installed — bash-preexec and the
  # tools built on it install one — so ours runs alongside it, not instead.
  # `trap -p` quotes its action; eval reads it back as the text it was, which is
  # what the chained call needs.
  __sivtr_previous_debug="$(trap -p DEBUG)"
  if [[ -n "$__sivtr_previous_debug" ]]; then
    __sivtr_previous_debug="${__sivtr_previous_debug#trap -- }"
    __sivtr_previous_debug="${__sivtr_previous_debug% DEBUG}"
    eval "__sivtr_previous_debug_action=${__sivtr_previous_debug}"
  fi
  trap '__sivtr_preexec' DEBUG
fi
# Hand the terminal to the capture proxy; the profile is sourced again inside
# it and installs the hooks above. Everything below the guard is skipped there.
if [[ "$0" != *brush* ]] && [[ -z "${SIVTR_PTY_PROXIED:-}" ]] && [[ $- == *i* ]] && [[ -z "${SIVTR_NO_PTY_PROXY:-}" ]] && command -v sivtr >/dev/null 2>&1; then
  exec sivtr pty-proxy run bash
fi
# <<< sivtr shell integration <<<


