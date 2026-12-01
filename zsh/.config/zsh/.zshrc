#
# Executes commands at the start of an interactive session.
#
# NOTE: this file is tracked in a PUBLIC dotfiles repo. Never put secrets here —
# put them in $ZDOTDIR/secrets.zsh, which is gitignored and sourced below.
#

# Source Prezto. It is installed under $ZDOTDIR here; $HOME/.zprezto is the
# upstream default and stays as a fallback. Checking only the latter is how this
# file silently ran without Prezto at all.
if [[ -s "${ZDOTDIR:-$HOME}/.zprezto/init.zsh" ]]; then
  source "${ZDOTDIR:-$HOME}/.zprezto/init.zsh"
elif [[ -s "$HOME/.zprezto/init.zsh" ]]; then
  source "$HOME/.zprezto/init.zsh"
fi

# Completions installed outside Prezto's fpath (deno, etc).
[[ -d "$ZDOTDIR/completions" ]] && fpath=("$ZDOTDIR/completions" $fpath)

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

# pnpm — global binaries. node and pnpm themselves come from mise; this is only
# where `pnpm add -g` puts its shims. Exported even when the directory does not
# exist yet, since pnpm reads it to decide where to install.
export PNPM_HOME=$XDG_DATA_HOME/pnpm
path_prepend $PNPM_HOME/bin   # pnpm >= 10
path_prepend $PNPM_HOME       # pnpm < 10 put shims directly in PNPM_HOME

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
path_prepend $HOME/.opencode/bin

unfunction path_prepend path_append

# Installer-written env scripts (deno, uv/pipx). Guarded like the paths above.
[[ -s "$HOME/.deno/env" ]] && source "$HOME/.deno/env"
[[ -s "$HOME/.local/bin/env" ]] && source "$HOME/.local/bin/env"

# envman
[[ -s "$HOME/.config/envman/load.sh" ]] && source "$HOME/.config/envman/load.sh"

# Google Cloud SDK (TODO: relocate out of ~/Downloads to e.g. ~/.local/share)
GCLOUD_SDK="$HOME/Downloads/google-cloud-sdk"
[[ -f "$GCLOUD_SDK/path.zsh.inc" ]] && source "$GCLOUD_SDK/path.zsh.inc"
[[ -f "$GCLOUD_SDK/completion.zsh.inc" ]] && source "$GCLOUD_SDK/completion.zsh.inc"

# mise (runtime version manager). Guarded — an unconditional eval prints
# "command not found" on every prompt on machines where mise is not installed.
(( $+commands[mise] )) && eval "$(mise activate zsh)"

# Aliases — all of them, in aliases.zsh. Keeping a second set inline here is
# what let the sourcing line go missing without anyone noticing.
# Guarded rather than assumed: a partial checkout or a not-yet-run install.sh
# should degrade to a working shell, not an error.
[[ -r "$ZDOTDIR/aliases.zsh" ]] && source "$ZDOTDIR/aliases.zsh"

# fzf keybindings and completion
[[ -f "$HOME/.fzf.zsh" ]] && source "$HOME/.fzf.zsh"

# Secrets (API keys, tokens). Gitignored — see secrets.zsh.example.
[[ -f "$ZDOTDIR/secrets.zsh" ]] && source "$ZDOTDIR/secrets.zsh"

# Starship prompt (replaces Spaceship — see ~/.config/starship.toml). Keep this
# last so it initializes after Prezto and wins the prompt.
eval "$(starship init zsh)"
