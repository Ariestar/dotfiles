# shellcheck shell=bash
if ! command -v atuin >/dev/null 2>&1; then
    return 0
fi

# Atuin's bash integration also runs under brush. Disable the AI `?` binding
# because brush's `bind` does not report a keymap and that binding fails.
eval "$(atuin init bash --disable-ai)"
