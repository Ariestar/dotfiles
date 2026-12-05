#!/bin/bash
# ==============================================================================
# Dotfiles Bootstrap Script (Chezmoi)
# Bootstraps chezmoi and applies configuration directly.
#
# Usage:
#   ./install.sh            # init + apply + verify
#   ./install.sh --dry-run  # preview, do not write targets
# ==============================================================================

set -euo pipefail

DRY_RUN=0
while [ $# -gt 0 ]; do
    case "$1" in
        --dry-run) DRY_RUN=1 ;;
        -h|--help) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "Unknown option: $1" >&2; exit 2 ;;
    esac
    shift
done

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

if [ "$DRY_RUN" -eq 1 ]; then
    echo "Initializing chezmoi from $SCRIPT_DIR (no apply)..."
    chezmoi init --source="$SCRIPT_DIR"
    echo "Previewing changes..."
    chezmoi --source="$SCRIPT_DIR" apply --dry-run --verbose
    echo "Dry-run complete; no targets were written."
    exit 0
fi

echo "Initializing and applying dotfiles with chezmoi..."
chezmoi init --apply --source="$SCRIPT_DIR"

echo "Verifying target state against the source..."
if ! chezmoi --source="$SCRIPT_DIR" verify; then
    echo "Verification failed: some targets differ from the source." >&2
    echo "Inspect with: chezmoi --source=\"$SCRIPT_DIR\" status" >&2
    exit 1
fi

echo "Dotfiles applied successfully."
