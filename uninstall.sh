#!/bin/bash
# ==============================================================================
# Dotfiles Uninstall Script (Chezmoi)
# Safely purges all chezmoi-managed targets.
# ==============================================================================

set -euo pipefail

if command -v chezmoi >/dev/null 2>&1; then
    echo "Purging all chezmoi-managed files and state..."
    chezmoi purge --force
    echo "Chezmoi targets removed."
else
    echo "chezmoi not found, skipping purge."
fi
