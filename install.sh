#!/usr/bin/env bash
#
# install.sh — install Homebrew packages, symlink configs into $HOME, and
# set up herdr integrations and plugins. Works on macOS and Linux; on a fresh
# Ubuntu machine run install-linux.sh instead (it installs zsh and Homebrew,
# then runs this).
# Safe to re-run.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
PACKAGES=(zsh starship mise herdr worktrunk git fresh gh scripts)
if [[ "$(uname -s)" == "Darwin" ]]; then
  # ghostty: the terminal app. lazygit: its config lives under ~/Library on macOS.
  # rex: Rex config (helpers.lua uses the macOS app path; Rex is not in Homebrew).
  PACKAGES+=(ghostty lazygit rex)
fi
HERDR_INTEGRATIONS=(claude)
HERDR_PLUGINS=(
  crokily/herdr-lazygit
  devashish2203/herdr-worktrunk
  smarzban/herdr-file-viewer
)

if ! command -v brew >/dev/null 2>&1; then
  echo "Error: Homebrew is not installed. See README.md." >&2
  exit 1
fi

echo "Installing Homebrew packages..."
brew bundle --file="$REPO_DIR/Brewfile"

echo "Symlinking configs..."
stow --no-folding --ignore='\.DS_Store' --dir="$REPO_DIR" --target="$HOME" --restow "${PACKAGES[@]}"

if [[ "$(uname -s)" == "Linux" ]]; then
  # lazygit reads ~/.config/lazygit on Linux; point it at the same repo file
  lazygit_config="$HOME/.config/lazygit/config.yml"
  if [[ ! -e "$lazygit_config" || -L "$lazygit_config" ]]; then
    mkdir -p "$(dirname "$lazygit_config")"
    ln -sfn "$REPO_DIR/lazygit/Library/Application Support/lazygit/config.yml" "$lazygit_config"
  else
    echo "  Skipping lazygit config: $lazygit_config already exists (not a symlink)"
  fi
fi

if [[ "$(uname -s)" == "Darwin" ]]; then
  # rex-worktrunk is a Lua plugin that init.lua requires. It's a git clone,
  # not tracked here; update it with: git -C ~/.config/rex/rex-worktrunk pull
  rex_worktrunk="$HOME/.config/rex/rex-worktrunk"
  if [[ -d "$rex_worktrunk/.git" ]]; then
    echo "Rex plugin rex-worktrunk: already installed"
  else
    echo "Installing Rex plugin rex-worktrunk..."
    git clone https://github.com/haxybaxy/rex-worktrunk "$rex_worktrunk"
  fi

  # Rex's settings and themes live in a plist that can't be symlinked, so
  # copy them in from app-settings.json. It refuses while Rex is running.
  if [[ -d /Applications/Rex.app ]]; then
    echo "Importing Rex settings and themes..."
    "$HOME/.local/bin/rex-settings.sh" import ||
      echo "  Skipped. Quit Rex, then run: rex-settings.sh import"
  else
    echo "Rex isn't installed; skipping its settings (install it, then run: rex-settings.sh import)"
  fi
fi

echo "Installing mise tools (Node)..."
mise install

echo "Enabling git hooks (gitleaks secret scan)..."
git -C "$REPO_DIR" config core.hooksPath .githooks

echo "Setting up herdr integrations..."
integration_status="$(herdr integration status 2>&1)"
for target in "${HERDR_INTEGRATIONS[@]}"; do
  # Optional: only integrate agents that are installed on this machine
  if ! command -v "$target" >/dev/null 2>&1; then
    echo "  $target: not installed, skipping (install it, then re-run this script)"
  elif grep -q "^${target}: current" <<<"$integration_status"; then
    echo "  $target: already current"
  else
    herdr integration install "$target"
  fi
done

echo "Installing herdr plugins..."
installed_plugins="$(herdr plugin list)"
for plugin in "${HERDR_PLUGINS[@]}"; do
  if grep -q "\[github:${plugin}@" <<<"$installed_plugins"; then
    echo "  $plugin: already installed"
  else
    herdr plugin install --yes "$plugin"
  fi
done

echo "Done. Open a new shell or run: source ~/.zshrc"
echo "Then: herdr server reload-config"
echo "Still manual (see README): gh auth login and the herdr agent skill (npx)."
