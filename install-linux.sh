#!/usr/bin/env bash
#
# install-linux.sh — set up this repo on Ubuntu (or another apt-based distro).
# Installs zsh and Homebrew's prerequisites with apt, installs Homebrew on
# Linux, then runs install.sh for the packages, configs, mise and herdr.
# Safe to re-run.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
LINUXBREW_PREFIX="/home/linuxbrew/.linuxbrew"
# Same font and version as the Mac's font-meslo-lg-nerd-font cask
NERD_FONT_VERSION="3.5.1"
FONT_DIR="$HOME/.local/share/fonts/MesloLGNerdFont"

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "Error: install-linux.sh is for Linux. On macOS, run ./install.sh." >&2
  exit 1
fi
if ! command -v apt-get >/dev/null 2>&1; then
  echo "Error: apt-get not found. This script supports Ubuntu/Debian." >&2
  exit 1
fi

# apt needs root; use sudo unless we're already root
if [[ $EUID -ne 0 ]]; then SUDO=sudo; else SUDO=""; fi

zsh_was_installed=false
command -v zsh >/dev/null 2>&1 && zsh_was_installed=true

echo "Installing apt packages (zsh, Homebrew prerequisites, font tools)..."
$SUDO apt-get update
$SUDO apt-get install -y zsh build-essential procps curl file git xz-utils fontconfig

# Homebrew casks don't work on Linux, so install the Nerd Font directly. Needed
# for icons (eza, starship) in a terminal running on this machine; over SSH,
# your Mac's terminal and font do the drawing.
if compgen -G "$FONT_DIR/MesloLGSNerdFontMono-Regular.ttf" >/dev/null; then
  echo "MesloLGS Nerd Font Mono already installed."
else
  # Only the MesloLGS Mono family (what Ghostty uses); the full archive is ~200 MB
  echo "Installing MesloLGS Nerd Font Mono $NERD_FONT_VERSION..."
  mkdir -p "$FONT_DIR"
  curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/download/v${NERD_FONT_VERSION}/Meslo.tar.xz" \
    | tar -xJ -C "$FONT_DIR" --wildcards 'MesloLGSNerdFontMono-*.ttf'
  fc-cache -f "$FONT_DIR" >/dev/null
fi

if [[ ! -x "$LINUXBREW_PREFIX/bin/brew" ]]; then
  echo "Installing Homebrew..."
  NONINTERACTIVE=1 /bin/bash -c \
    "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
else
  echo "Homebrew already installed."
fi
eval "$("$LINUXBREW_PREFIX/bin/brew" shellenv)"

"$REPO_DIR/install.sh"

zsh_path="$(command -v zsh)"   # apt's zsh (/usr/bin/zsh), which is listed in /etc/shells
current_shell="$(getent passwd "$USER" | cut -d: -f7)"

echo
if [[ "$zsh_was_installed" == false ]]; then
  echo "zsh was installed."
fi
if [[ "$(basename "$current_shell")" != "zsh" ]]; then
  echo "Your login shell is $current_shell. To make zsh your default shell, run:"
  echo
  echo "    chsh -s $zsh_path"
  echo
  echo "Then log out and back in (or start a new SSH session) for it to take effect."
  echo "To try zsh first without changing anything, just run: zsh"
else
  echo "zsh is already your default shell. Start a new shell to load the config: exec zsh"
fi
echo
echo "If you use a terminal on this machine's desktop, set its font to"
echo "\"MesloLGS Nerd Font Mono\" so icons display (Ghostty config: font-family)."
