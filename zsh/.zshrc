# ---- PATH ----
# Homebrew is set up in .zshenv (all shells) and .zprofile (login shells)
typeset -U path fpath                        # drop duplicate entries
path=("$HOME/.local/bin" $path)

# Default editor (used by git, lazygit, and herdr-file-viewer's `e` key)
export EDITOR="fresh"
export VISUAL="fresh"

# ---- mise (tool versions: node, python, ...; global list in ~/.config/mise/config.toml) ----
if command -v mise >/dev/null 2>&1; then eval "$(mise activate zsh)"; fi

# Fallback prompt if starship isn't installed (starship replaces it)
export PS1="%F{135}%1~ %# "

# history setup
HISTFILE=$HOME/.zhistory
SAVEHIST=50000
HISTSIZE=55000   # larger than SAVEHIST so hist_expire_dups_first has room to drop dups
setopt share_history
setopt hist_expire_dups_first
setopt hist_ignore_dups
setopt hist_verify

# completion using arrow keys (based on history)
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

# ---- Tab completion ----
autoload -Uz compinit && compinit

# ---- fzf: Ctrl-R history search, Ctrl-T insert file path, Alt-C cd into dir ----
source <(fzf --zsh)
source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
# /Library is anchored, so it only skips ~/Library when searching from $HOME (macOS)
export FZF_DEFAULT_COMMAND="fd --hidden --strip-cwd-prefix --exclude .git --exclude /Library"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type=d --hidden --strip-cwd-prefix --exclude .git --exclude /Library"
export FZF_DEFAULT_OPTS="--height 50% --layout=default --border --color=hl:#2dd4bf"

# Setup fzf previews
export FZF_CTRL_T_OPTS="--preview 'bat --color=always -n --line-range :500 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --icons=always --tree --color=always {} | head -200'"

# ---- Eza (better ls) -----
alias ls="eza --icons --grid --group-directories-first"

if command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init zsh)"; fi

# ---- herdr completions ----
if command -v herdr >/dev/null 2>&1; then source <(herdr completion zsh); fi

# ---- Zoxide (better cd) ----
eval "$(zoxide init zsh)"
alias cd="z"

# Starship
export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"
# starship config palette $STARSHIP_THEME

# Report the working directory to the terminal (OSC 7) so Rex and other
# terminals know each pane's folder.
_osc7_pwd() { printf '\e]7;file://%s%s\e\\' "$HOST" "${PWD// /%20}" }
autoload -Uz add-zsh-hook && add-zsh-hook chpwd _osc7_pwd && _osc7_pwd

# Machine-specific settings and secrets (not tracked in git)
[ -f ~/.zshrc.local ] && source ~/.zshrc.local

# Must be sourced last so it can wrap every widget defined above
source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
