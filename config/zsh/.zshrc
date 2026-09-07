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
