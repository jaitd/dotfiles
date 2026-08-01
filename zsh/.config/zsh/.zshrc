#
# Executes commands at the start of an interactive session.
#
# NOTE: this file is tracked in a PUBLIC dotfiles repo. Never put secrets here —
# put them in $ZDOTDIR/secrets.zsh, which is gitignored and sourced below.
#

# Source Prezto.
if [[ -s "$HOME/.zprezto/init.zsh" ]]; then
  source "$HOME/.zprezto/init.zsh"
fi

# Editor. .zprofile falls back to nano when these are unset; override it here so
# git, less and friends all land in nvim.
export VISUAL=nvim
export EDITOR=$VISUAL

# PATH. .zprofile declares `typeset -gU path`, so duplicates collapse by
# themselves; these only add directories that actually exist, which keeps PATH
# free of entries for tools a given machine does not have. Package managers
# differ per host (brew here, apt/pacman elsewhere) but the layout does not.
path_prepend() { [[ -d $1 ]] && path=($1 $path) }
path_append()  { [[ -d $1 ]] && path=($path $1) }

# The one place non-brew user binaries land: uv, pipx, cargo-installed shims.
path_prepend $HOME/.local/bin

# pnpm — global binaries. Prefers the XDG location but falls back to pnpm's
# macOS default, because migrating means regenerating every global shim (they
# bake absolute paths into NODE_PATH) and re-running `pnpm install` in each
# project (node_modules symlinks into the store by absolute path). Drops to a
# single branch once one of the two is gone. Exported even when neither exists,
# since `pnpm setup` reads it to decide where to install.
export PNPM_HOME=$XDG_DATA_HOME/pnpm
[[ ! -d $PNPM_HOME && -d $HOME/Library/pnpm ]] && export PNPM_HOME=$HOME/Library/pnpm
path_prepend $PNPM_HOME

# Rust. rustup owns ~/.cargo and ~/.rustup and records absolute paths in its
# toolchain metadata, so these are deliberately NOT moved under $XDG_DATA_HOME.
path_append $HOME/.cargo/bin

# Installer-managed locations. Present where the tool was installed by its own
# script, absent where it came from a package manager instead — the guards mean
# the same config is correct either way.
export N_PREFIX=$HOME/n
path_append $HOME/.deno/bin
path_append $HOME/.fly/bin
path_append $N_PREFIX/bin
path_append $HOME/.turso
path_append $HOME/.pulumi/bin

unfunction path_prepend path_append

# envman
[[ -s "$HOME/.config/envman/load.sh" ]] && source "$HOME/.config/envman/load.sh"

# Google Cloud SDK (TODO: relocate out of ~/Downloads to e.g. ~/.local/share)
GCLOUD_SDK="$HOME/Downloads/google-cloud-sdk"
[[ -f "$GCLOUD_SDK/path.zsh.inc" ]] && source "$GCLOUD_SDK/path.zsh.inc"
[[ -f "$GCLOUD_SDK/completion.zsh.inc" ]] && source "$GCLOUD_SDK/completion.zsh.inc"

# mise (runtime version manager). Guarded — an unconditional eval prints
# "command not found" on every prompt on machines where mise is not installed.
(( $+commands[mise] )) && eval "$(mise activate zsh)"

# Aliases
alias p="pnpm"
# NOTE: `gir` is not a command — this alias has never worked. Did you mean
# `git reset --hard @{u}`? Left as-is because that would be destructive.
alias gro="gir --hard @{u}"
# Only alias claude when the local install exists; otherwise fall through to
# whatever is on PATH (Homebrew, npm -g), which is the usual case.
[[ -x "$HOME/.claude/local/claude" ]] && alias claude="$HOME/.claude/local/claude"

# Secrets (API keys, tokens). Gitignored — see secrets.zsh.example.
[[ -f "$ZDOTDIR/secrets.zsh" ]] && source "$ZDOTDIR/secrets.zsh"

# Starship prompt (replaces Spaceship — see ~/.config/starship.toml). Keep this
# last so it initializes after Prezto and wins the prompt.
eval "$(starship init zsh)"
