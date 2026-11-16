# Login shells: macOS's /etc/zprofile runs path_helper after .zshenv, which
# moves system dirs ahead of Homebrew. Re-run shellenv to put Homebrew first.
for brew_bin in /opt/homebrew/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  [ -x "$brew_bin" ] && eval "$("$brew_bin" shellenv)" && break
done
unset brew_bin
