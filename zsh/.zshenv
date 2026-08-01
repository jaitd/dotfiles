# XDG base directories. Declared here rather than in .zshrc because ZDOTDIR is
# derived from XDG_CONFIG_HOME below, and because non-interactive shells need
# them too. Respect the environment if something upstream already set them.
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

# Point zsh at the XDG config location; all other runcoms live in $ZDOTDIR.
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

# Prezto: ensure non-login, non-interactive shells have a defined environment.
if [[ ( "$SHLVL" -eq 1 && ! -o LOGIN ) && -s "${ZDOTDIR:-$HOME}/.zprofile" ]]; then
  source "${ZDOTDIR:-$HOME}/.zprofile"
fi
