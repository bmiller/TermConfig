# TermConfig

My terminal setup: the configs for zsh, Ghostty, starship, herdr, Rex, worktrunk, git and fresh, plus a few helper scripts. Configs are symlinked into `$HOME` with [GNU Stow](https://www.gnu.org/software/stow/), so edits made in place go straight into the repo.

## Quick start (macOS)

1. **Install Homebrew**

   ```sh
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```

2. **Clone and install**

   ```sh
   git clone https://github.com/bmiller/TermConfig.git ~/TermConfig
   cd ~/TermConfig
   ./install.sh
   ```

   This runs `brew bundle` on the [`Brewfile`](Brewfile), stows every config package into `$HOME`, installs Node with mise, turns on the secret-scanning git hook, and installs the herdr integration and plugins. It skips anything that's already done, so it's safe to re-run.

3. **Finish the [manual setup](#manual-setup)** below, then reload:

   ```sh
   source ~/.zshrc
   herdr server reload-config
   ```

> **Existing files:** Stow won't overwrite a real file that's already in place (for example a default `~/.zshrc`). Back it up and delete it, then re-run `./install.sh`. Or run `stow --adopt -t ~ <package>` followed by `git checkout .` to replace it with the repo version.

## Linux (Ubuntu)

```sh
git clone https://github.com/bmiller/TermConfig.git ~/TermConfig
cd ~/TermConfig
./install-linux.sh
```

This uses `apt` (with `sudo`) to install zsh and the build tools Homebrew needs, installs [Homebrew on Linux](https://docs.brew.sh/Homebrew-on-Linux) in `/home/linuxbrew/.linuxbrew`, then runs `./install.sh`. The CLI tools come from the same `Brewfile`, so versions match the Mac. At the end it prints the `chsh` command to make zsh your default shell, if it isn't already.

Differences from macOS:

- **Skipped:** Ghostty and mole (macOS-only).
- **Nerd Font:** Homebrew can't install fonts on Linux, so `install-linux.sh` downloads MesloLGS Nerd Font Mono (same font and version as the Mac's Ghostty) into `~/.local/share/fonts`. It's only used by a terminal running on that machine; over SSH, your Mac's Ghostty and font draw the icons. In a local terminal, set the font to `MesloLGS Nerd Font Mono`.
- **Claude Code is optional:** the herdr integration for Claude is skipped if `claude` isn't installed. Install it later and re-run `./install.sh` to add it.
- **lazygit:** the config is linked to `~/.config/lazygit/config.yml` instead of `~/Library/Application Support/lazygit/`.
- **`clean-derived-data.sh`:** still installed (worktrunk's hook calls it) but does nothing, since there's no Xcode.

Then finish the [manual setup](#manual-setup) as on macOS.

## What's included

### Configs

| Package     | Links to                         |
| ----------- | -------------------------------- |
| `zsh`       | `~/.zshrc`, `~/.zprofile`, `~/.zshenv` |
| `ghostty`   | `~/.config/ghostty/config`       |
| `mise`      | `~/.config/mise/config.toml` (global tool versions; currently Node LTS) |
| `starship`  | `~/.config/starship/starship.toml` (prompt; `ghostty` palette matches Ghostty's Builtin Pastel Dark theme) |
| `herdr`     | `~/.config/herdr/config.toml`, plus plugin configs under `~/.config/herdr/plugins/config/` (`herdr-file-viewer/config.toml`, `herdr-lazygit/lazygit-user.yml`) |
| `worktrunk` | `~/.config/worktrunk/config.toml`|
| `git`       | `~/.config/git/config` (shared settings) and `~/.config/git/ignore` |
| `lazygit`   | `~/Library/Application Support/lazygit/config.yml` (standalone lazygit; inside herdr it uses `lazygit-user.yml`) |
| `rex`       | `~/.config/rex/*.lua` and `app-settings.json` (macOS only, since `helpers.lua` uses the Mac app path; key bindings and actions for [Rex](#rex)) |
| `fresh`     | `~/.config/fresh/config.json`    |
| `gh`        | `~/.config/gh/config.yml` (settings and aliases; the auth token in `hosts.yml` is not tracked) |
| `scripts`   | `~/.local/bin/*.sh`              |

### Scripts

These are installed to `~/.local/bin`, which `.zshrc` puts on your `PATH`.

- **`clean-derived-data.sh`**: deletes the Xcode DerivedData folders for a worktree. worktrunk runs it automatically as a `pre-remove` hook.
- **`rex-settings.sh export|import`**: copies Rex's settings and custom themes between this Mac and `~/.config/rex/app-settings.json`. See [Rex](#rex).

### Tools (from the Brewfile)

| Tool | Description |
| ---- | ----------- |
| [Ghostty](https://ghostty.org) | Terminal app |
| MesloLG Nerd Font | Font with icons, used by Ghostty and eza |
| zsh-autosuggestions | Suggests commands from your history as you type |
| zsh-syntax-highlighting | Highlights commands as you type them |
| eza | A better `ls` (aliased to `ls`) |
| [starship](https://starship.rs) | Shell prompt (directory, git branch/status, Python, command duration) |
| zoxide | A better `cd` that remembers directories you've visited; jump back with part of the name |
| bat | `cat` with syntax highlighting |
| fzf | Interactive fuzzy picker. In the shell: `Ctrl-R` searches history, `Ctrl-T` inserts a file path, `Alt-C` jumps into a directory |
| fd | Fast `find`; fzf uses it to list files (shows hidden files, skips `.git` and `~/Library`) |
| gh | GitHub CLI |
| jq | Command-line JSON processor |
| jless | Interactive viewer for JSON and YAML; collapse and search large files |
| lazygit | Terminal UI for git |
| delta (`git-delta`) | Syntax-highlighted diffs for `git diff`, lazygit and herdr-file-viewer |
| fresh (`fresh-editor`) | Terminal text editor; set as `$EDITOR` in `.zshrc` |
| mole | Cleans up files to free disk space |
| taproom | Terminal UI for Homebrew |
| worktrunk | Git worktree manager (`wt`) |
| [herdr](https://herdr.dev) | Terminal multiplexer and agent coordinator |
| mise | Installs and switches tool versions (Node, Python, ...); replaces nvm and loads much faster. Pin per project with `mise use node@22` |
| btop | Terminal system monitor: CPU, memory, disk, network and processes |
| stow | Symlinks the configs in this repo |
| gitleaks | Scans commits for secrets (pre-commit hook) |

## Manual setup

These steps aren't handled by `install.sh`.

### GitHub CLI

```sh
gh auth login
```

### herdr agent skill

`install.sh` already installs the Claude [integration](https://herdr.dev/docs/integrations/) and the plugins (listed in `HERDR_INTEGRATIONS` and `HERDR_PLUGINS`). The agent skill needs Node, which `install.sh` installs with mise:

```sh
npx skills add herdrdev/herdr --skill herdr -g
```

### Rex

Rex can't be installed with Homebrew yet, so install the app yourself. `install.sh` links its config into `~/.config/rex` and clones the [rex-worktrunk](https://github.com/haxybaxy/rex-worktrunk) plugin there (update it with `git -C ~/.config/rex/rex-worktrunk pull`).

**Settings and themes** (appearance, theme choice, custom themes, tab style, cursor, font size and similar) are stored by macOS in `~/Library/Preferences/com.superlogical.rex.plist`, not in `~/.config/rex`. That file also holds window positions, sessions and server state, and macOS replaces it rather than following a symlink, so it isn't linked. Instead `rex-settings.sh` copies a chosen set of keys to and from `~/.config/rex/app-settings.json`:

- **After changing settings or themes in Rex:** run `rex-settings.sh export`, then commit and push.
- **On the other Mac:** `git pull`, quit Rex, run `rex-settings.sh import`, and reopen Rex. (`install.sh` runs the import too, when Rex isn't running.)

The network settings (remote control and Tailscale access) are left out on purpose, so each Mac keeps its own. To sync another setting, add its key to `KEYS` in the script.

`ship-it.lua` isn't tracked, because the script it runs (`~/shellScripts/ship-it.sh`) isn't either. `init.lua` loads it only if it's there, so on a machine without it the `Ctrl-B Shift-S` binding is just skipped. Copy it into `~/.config/rex/` by hand where you want it.

### Machine-specific settings and secrets

`.zshrc` sources `~/.zshrc.local` if it exists. That file isn't tracked, so use it for API keys and anything that should only apply to one machine:

```sh
# ~/.zshrc.local
export OPENROUTER_API_KEY='...'
```

### Git identity

Shared git settings are tracked in `~/.config/git/config`. Your name and email go in `~/.gitconfig`, which isn't tracked, so each machine (or teammate) sets their own. Git reads both files automatically.

```sh
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

Don't set `core.excludesfile`. If it's set, git ignores `~/.config/git/ignore`.

### Secret scanning

`install.sh` turns on a pre-commit hook (`.githooks/pre-commit`) that runs [gitleaks](https://github.com/gitleaks/gitleaks) on staged changes. If it finds something that looks like a secret, the commit is blocked. To fix it, move the value into `~/.zshrc.local`. For a false positive, add a `gitleaks:allow` comment on that line.

If you cloned the repo without running `install.sh`, enable the hook yourself:

```sh
git config core.hooksPath .githooks
```

## Day-to-day

- **Edit configs in place** (for example `~/.config/ghostty/config`). They're symlinks, so the change shows up in the repo right away. Commit and push.
- **On other machines**, run `git pull`. Configs that are already linked update immediately.
- **New package or new file in a package:** re-run `./install.sh`, or `stow --no-folding -t ~ <package>`.
- **Adding a new config:** mirror its path under a new package folder (for example `foo/.config/foo/config`), add the package to `PACKAGES` in `install.sh`, and run it.
- **Adding a Homebrew tool:** add it to the `Brewfile`, then run `brew bundle`.
- **Adding a herdr plugin or integration:** add it to `HERDR_PLUGINS` or `HERDR_INTEGRATIONS` in `install.sh`, then re-run it.

Always use `--no-folding` with stow. Without it, Stow may symlink a whole directory like `~/.config/herdr`, and then herdr's logs, sockets and session files would end up inside the repo.
