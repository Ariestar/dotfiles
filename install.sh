#!/bin/bash
# ==============================================================================
# Dotfiles Installation Script (chezmoi)
# Bootstraps chezmoi, links ~/dotfiles, writes chezmoi.toml and applies.
# Works on Windows (git-bash), macOS and Linux.
# ==============================================================================

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_LINK="$HOME/dotfiles"

is_windows() {
    uname -s | grep -qiE 'mingw|msys|cygwin'
}

check_cmd() {
    command -v "$1" >/dev/null 2>&1
}

# ------------------------------------------------------------------------------
# 1. Install chezmoi if missing
# ------------------------------------------------------------------------------
if ! check_cmd chezmoi; then
    echo -e "${YELLOW}chezmoi not found. Installing...${NC}"
    if is_windows; then
        if check_cmd scoop; then
            scoop install chezmoi
        elif check_cmd winget; then
            winget install --id twpayne.chezmoi
        else
            echo -e "${RED}Please install chezmoi first: scoop install chezmoi${NC}"
            exit 1
        fi
    elif check_cmd brew; then
        brew install chezmoi
    else
        sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply --source "$SCRIPT_DIR"
        exit 0
    fi
else
    echo -e "${GREEN}chezmoi is already installed${NC}"
fi

# ------------------------------------------------------------------------------
# 2. Ensure ~/dotfiles symlink points to this repo
#    ($env:DOTFILES convention used by nushell env.nu and PS profiles)
# ------------------------------------------------------------------------------
if [ -L "$DOTFILES_LINK" ] && [ "$(readlink "$DOTFILES_LINK")" = "$SCRIPT_DIR" ]; then
    echo -e "${GREEN}~/dotfiles is correct${NC}"
else
    if [ -e "$DOTFILES_LINK" ] || [ -L "$DOTFILES_LINK" ]; then
        BACKUP="$DOTFILES_LINK.bak.$(date +%Y%m%d%H%M%S)"
        echo -e "${YELLOW}Backing up existing ~/dotfiles -> $BACKUP${NC}"
        mv "$DOTFILES_LINK" "$BACKUP"
    fi
    ln -s "$SCRIPT_DIR" "$DOTFILES_LINK"
    echo -e "${CYAN}Linked ~/dotfiles -> $SCRIPT_DIR${NC}"
fi

# ------------------------------------------------------------------------------
# 3. Write chezmoi config (sourceDir = this repo)
# ------------------------------------------------------------------------------
SOURCE_DIR="$SCRIPT_DIR"
if is_windows; then
    SOURCE_DIR="$(cygpath -m "$SCRIPT_DIR")"
fi

if is_windows || [ -n "${XDG_CONFIG_HOME:-}" ]; then
    CHEZMOI_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/chezmoi"
else
    CHEZMOI_DIR="$HOME/Library/Application Support/chezmoi"
fi

mkdir -p "$CHEZMOI_DIR"
if [ ! -f "$CHEZMOI_DIR/chezmoi.toml" ]; then
    printf 'sourceDir = "%s"\n' "$SOURCE_DIR" > "$CHEZMOI_DIR/chezmoi.toml"
    echo -e "${CYAN}Wrote $CHEZMOI_DIR/chezmoi.toml (sourceDir = $SOURCE_DIR)${NC}"
else
    echo -e "${YELLOW}$CHEZMOI_DIR/chezmoi.toml already exists, keeping it${NC}"
fi

# ------------------------------------------------------------------------------
# 4. Apply all configs
# ------------------------------------------------------------------------------
echo -e "${CYAN}Applying dotfiles with chezmoi...${NC}"
chezmoi apply

echo -e "${GREEN}Installation complete${NC}"
