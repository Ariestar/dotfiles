#!/bin/bash
# ==============================================================================
# Dotfiles Uninstall Script (Chezmoi)
#
# SAFE BY DEFAULT: prints what would be removed and does nothing.
# Pass --execute to back up, confirm, and purge.
#
# Before purging it writes a timestamped backup under
#   ${XDG_DATA_HOME:-$HOME/.local/share}/chezmoi-backups/<stamp>/
# containing:
#   - targets.tar.gz   : the current managed target tree (chezmoi archive)
#   - source.tar.gz    : the chezmoi source directory
#   - managed-files.txt: the managed file list
#   - chezmoi.toml     : your chezmoi config, when present
#
# Usage:
#   ./uninstall.sh                  # preview only
#   ./uninstall.sh --execute        # back up, ask for confirmation, purge
#   ./uninstall.sh --execute --yes  # no prompt (automation)
#   ./uninstall.sh --backup-dir DIR # put backups under DIR
# ==============================================================================

set -euo pipefail

EXECUTE=0
ASSUME_YES=0
BACKUP_ROOT="${XDG_DATA_HOME:-$HOME/.local/share}/chezmoi-backups"

usage() {
    sed -n '2,26p' "$0" | sed 's/^# \{0,1\}//'
}

while [ $# -gt 0 ]; do
    case "$1" in
        --execute)    EXECUTE=1 ;;
        --yes|-y)     ASSUME_YES=1 ;;
        --backup-dir) BACKUP_ROOT="${2:?--backup-dir needs a value}"; shift ;;
        -h|--help)    usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

if ! command -v chezmoi >/dev/null 2>&1; then
    echo "chezmoi not found; nothing to purge." >&2
    exit 1
fi

# Append who invoked this script and from which parent process. This is the
# trace we were missing after the December incident.
mkdir -p "$BACKUP_ROOT"
{
    printf '%s user=%s pid=%s ppid=%s args=%s\n' \
        "$(date -Is)" "$(whoami)" "$$" "$PPID" "$*"
    ps -o args= -p "$PPID" 2>/dev/null | sed 's/^/  parent: /' || true
} >> "$BACKUP_ROOT/audit.log" 2>/dev/null || true

SOURCE="$(chezmoi source-path 2>/dev/null || true)"
if [ -z "$SOURCE" ] || [ ! -d "$SOURCE" ]; then
    echo "chezmoi source directory not found: '${SOURCE:-<none>}'" >&2
    echo "Refusing to purge: restore the chezmoi source/config first." >&2
    exit 1
fi

# chezmoi purge removes the source directory. If the source is the root of a
# git checkout, that would delete .git too. Refuse instead of guessing.
if [ -d "$SOURCE/.git" ]; then
    echo "Refusing: chezmoi source is a git repository root ($SOURCE)." >&2
    echo "Point chezmoi at a subdirectory (for example home/) or back up the repo first." >&2
    exit 1
fi

MANAGED="$(chezmoi managed --include=files 2>/dev/null || true)"
COUNT="$(printf '%s\n' "$MANAGED" | sed '/^$/d' | wc -l | tr -d ' ')"
COUNT="${COUNT:-0}"

echo "chezmoi source : $SOURCE"
echo "managed files  : $COUNT"
printf '%s\n' "$MANAGED" | sed '/^$/d' | head -n 20 | sed 's/^/  /'
if [ "$COUNT" -gt 20 ]; then
    echo "  ... ($((COUNT - 20)) more)"
fi

if [ "$EXECUTE" -eq 0 ]; then
    echo
    echo "Dry-run only. Re-run with --execute to back up and purge."
    echo "chezmoi purge would remove the $COUNT files above plus the source/state."
    exit 0
fi

STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$BACKUP_ROOT/$STAMP"
mkdir -p "$BACKUP_DIR"

# Git Bash sees D:/... paths; GNU tar reads "D:" as a remote host. Convert to
# a POSIX path when cygpath is available (Git for Windows), otherwise use it
# as-is (Linux/macOS).
if command -v cygpath >/dev/null 2>&1; then
    SOURCE_TAR_PATH="$(cygpath -u "$SOURCE")"
else
    SOURCE_TAR_PATH="$SOURCE"
fi
SOURCE_PARENT="$(dirname "$SOURCE_TAR_PATH")"
SOURCE_BASE="$(basename "$SOURCE_TAR_PATH")"

echo
echo "Backing up to $BACKUP_DIR ..."
chezmoi archive --output "$BACKUP_DIR/targets.tar.gz"
printf '%s\n' "$MANAGED" | sed '/^$/d' > "$BACKUP_DIR/managed-files.txt"
tar -czf "$BACKUP_DIR/source.tar.gz" -C "$SOURCE_PARENT" "$SOURCE_BASE"
if [ -f "$HOME/.config/chezmoi/chezmoi.toml" ]; then
    cp -a "$HOME/.config/chezmoi/chezmoi.toml" "$BACKUP_DIR/chezmoi.toml"
fi
echo "Backup complete."

if [ "$ASSUME_YES" -eq 0 ]; then
    echo
    echo "This will delete all $COUNT managed files, the source directory and"
    echo "chezmoi state. Type PURGE to continue:"
    read -r answer
    if [ "$answer" != "PURGE" ]; then
        echo "Aborted. Nothing was deleted; the backup is at $BACKUP_DIR"
        exit 1
    fi
fi

chezmoi purge --force

echo
echo "Purged. To restore:"
echo "  tar -xzf \"$BACKUP_DIR/source.tar.gz\" -C \"$SOURCE_PARENT\""
echo "  chezmoi init --apply --source=\"$SOURCE\""
echo "  # or, for the target tree only:"
echo "  tar -xzf \"$BACKUP_DIR/targets.tar.gz\" -C \"$HOME\""
