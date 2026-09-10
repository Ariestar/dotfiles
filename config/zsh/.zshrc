# ==============================================================================
# Zsh Configuration
# Links: starship / zoxide / atuin / fzf / lsd / bat
# ==============================================================================

# ------------------------------------------------------------------------------
# Homebrew
# ------------------------------------------------------------------------------
if [ -d /home/linuxbrew/.linuxbrew ]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
elif [ -d /opt/homebrew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# mise (runtime version manager: python, node, ...)
if command -v mise &> /dev/null; then
    eval "$(mise activate zsh)"
fi

# Dotfiles repo path
export DOTFILES="$HOME/dotfiles"

# ------------------------------------------------------------------------------
# History
# ------------------------------------------------------------------------------
HISTFILE="$HOME/.local/share/zsh/history"
HISTSIZE=10000
SAVEHIST=10000
setopt appendhistory         # Append history (no overwrite)
setopt sharehistory          # Share history between sessions
setopt histignoredups        # Skip duplicates
setopt histignorespace       # Strip leading spaces before saving

# ------------------------------------------------------------------------------
# Completion
# ------------------------------------------------------------------------------
# Homebrew-provided completions (zsh-completions + formulae completion scripts)
if [ -d "$(brew --prefix)/share/zsh-completions" ]; then
    FPATH="$(brew --prefix)/share/zsh-completions:$FPATH"
fi
autoload -Uz compinit && compinit
setopt autocd                # cd by typing directory name
setopt interactivecomments   # Allow comments in interactive shell

# ------------------------------------------------------------------------------
# Key bindings: fzf + zoxide
# ------------------------------------------------------------------------------
if command -v fzf &> /dev/null; then
    source <(fzf --zsh)
fi

if command -v zoxide &> /dev/null; then
    eval "$(zoxide init zsh)"   # `z` for smart cd
fi

if command -v atuin &> /dev/null; then
    eval "$(atuin init zsh)"    # smarter history (Ctrl+R)
fi

# ------------------------------------------------------------------------------
# Suggestions & syntax highlighting (smart typing completion)
# Must load BEFORE starship (which sets the prompt)
# ------------------------------------------------------------------------------
if [ -f "$(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]; then
    source "$(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

if [ -f "$(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]; then
    source "$(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# ------------------------------------------------------------------------------
# Aliases
# ------------------------------------------------------------------------------
command -v lsd &> /dev/null && alias ls='lsd' && alias ll='lsd -la' && alias la='lsd -a'
command -v bat &> /dev/null && alias cat='bat --paging=never'
command -v duf &> /dev/null && alias df='duf'
command -v dust &> /dev/null && alias du='dust'
alias dot='cd "$DOTFILES"'

# ------------------------------------------------------------------------------
# Prompt
# ------------------------------------------------------------------------------
command -v starship &> /dev/null && eval "$(starship init zsh)"

. "$HOME/.local/bin/env"

# >>> sivtr shell integration >>>
export SIVTR_TERMINAL_ID="$$"
_sivtr_precmd() {
  local exit_status=$?
  export SIVTR_LAST_COMMAND="$(fc -ln -1)"
  export SIVTR_LAST_COMMAND_ID="$HISTCMD"
  if [[ -n "${SIVTR_NEXT_COMMAND_CWD:-}" ]]; then
    export SIVTR_COMMAND_CWD="$SIVTR_NEXT_COMMAND_CWD"
  else
    unset SIVTR_COMMAND_CWD
  fi
  export SIVTR_LAST_EXIT_CODE="$exit_status"
  export SIVTR_COMMAND_ENDED_AT="$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)"
  unset SIVTR_COMMAND_DURATION_MS
  export SIVTR_LAST_PROMPT="$(print -P "$PROMPT")"
  sivtr flush >/dev/null 2>&1 || true
  export SIVTR_NEXT_COMMAND_CWD="$PWD"
  return $exit_status
}
if [[ " ${precmd_functions[*]:-} " != *" _sivtr_precmd "* ]]; then
  precmd_functions=(_sivtr_precmd $precmd_functions)
fi
# <<< sivtr shell integration <<<

