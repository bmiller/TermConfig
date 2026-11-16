# Read by every zsh, including non-interactive ones like `ssh host cmd` and
# `herdr --remote`, so Homebrew tools are found there too.
# Homebrew lives in /opt/homebrew on macOS and /home/linuxbrew/.linuxbrew on Linux.
for brew_bin in /opt/homebrew/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  [ -x "$brew_bin" ] && eval "$("$brew_bin" shellenv)" && break
done
unset brew_bin
