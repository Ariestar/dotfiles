#!/bin/bash
# ==============================================================================
# Dotfiles Bootstrap Script (Chezmoi)
# Bootstraps chezmoi and applies configuration directly.
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v chezmoi >/dev/null 2>&1; then
    echo "chezmoi not found. Installing..."
    if command -v brew >/dev/null 2>&1; then
        brew install chezmoi
    elif command -v scoop >/dev/null 2>&1; then
        scoop install chezmoi
    elif command -v winget >/dev/null 2>&1; then
        winget install --id twpayne.chezmoi --accept-source-agreements --accept-package-agreements
    else
        sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin"
        export PATH="$HOME/.local/bin:$PATH"
    fi
fi

echo "Initializing and applying dotfiles with chezmoi..."
chezmoi init --apply --source="$SCRIPT_DIR"

echo "Dotfiles applied successfully."
