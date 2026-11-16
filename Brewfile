# Install everything with: brew bundle --file=~/TermConfig/Brewfile

# Terminal + font (macOS only; on Linux the terminal app runs on your Mac)
if OS.mac?
  cask "ghostty"
  cask "font-meslo-lg-nerd-font"
end

# Shell
brew "zsh-autosuggestions"
brew "zsh-syntax-highlighting"
brew "eza"
brew "zoxide"
brew "starship"

# CLI tools
brew "bat"
brew "fzf"
brew "fd"
brew "gh"
brew "jq"
brew "jless"
brew "lazygit"
brew "git-delta"
brew "fresh-editor"
brew "mole" if OS.mac?   # macOS-only disk cleaner
brew "taproom"
brew "worktrunk"
brew "herdr"
brew "mise"
brew "btop"

# Dotfile management + secret scanning
brew "stow"
brew "gitleaks"
