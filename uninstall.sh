#!/bin/bash
# ==============================================================================
# Dotfiles Uninstall Script (chezmoi)
# Removes all chezmoi-managed targets and the ~/dotfiles symlink.
# ==============================================================================

set -e

YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

if command -v chezmoi >/dev/null 2>&1; then
    echo -e "${RED}Removing all chezmoi-managed targets...${NC}"
    chezmoi destroy -f
else
    echo -e "${YELLOW}chezmoi not found, skipping chezmoi destroy${NC}"
fi

if [ -L "$HOME/dotfiles" ]; then
    echo -e "${CYAN}Removing ~/dotfiles symlink${NC}"
    rm "$HOME/dotfiles"
fi

echo -e "${GREEN}Cleanup complete${NC}"
