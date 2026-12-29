# Configurations in motion


This repository contains only the CLI and terminal-based tools that I take with me to every machine.

## Contents
- **Neovim** (`nvim/`)
- **Herdr** (`herdr/`) - Terminal multiplexer config (Dark Nord `#161920` theme, `Ctrl+A` prefix, `prefix+d` detach, `prefix+shift+y` full scrollback copy, system toasts; in-app toasts on WSL)
- **Tmux** (`tmux/`)
- **Zsh** (`zsh/`)
- **Alacritty** (`alacritty/`)
- **Btop** (`btop/`)
- **Bin / Scripts** (`bin/`) - CLI utilities: `agent-bus` (cross-session agent messaging), `herdr-smart` (Herdr session launcher) and `clip-copy` (stdin to system clipboard on WSL, Wayland or X11; used by Herdr and tmux)
- **Claude Code** (`claude/`) - Multi-agent coordination instructions (as a rules file, safe to combine with another Claude config)

## Installation

This repository is designed to be managed with [GNU Stow](https://www.gnu.org/software/stow/).

```bash
# 1. Clone the repository
git clone https://github.com/junaid9pk/dots.git ~/dots
cd ~/dots

# 2. Stow the tools you want to use
mkdir -p ~/.config/herdr ~/.claude/rules ~/.local/bin   # see notes below
stow nvim herdr tmux zsh alacritty btop bin claude
```

Create `~/.config/herdr` (and `~/.claude/rules`, `~/.local/bin`) before stowing so runtime state and unrelated local binaries/rules stay outside the repo. If `stow` reports a conflict (for example, an existing unlinked `~/.config/herdr/config.toml`, or `~/.local/bin/agent-bus` already linked from `~/code/skills`), back up or remove that existing target first (or skip `bin` if `agent-bus` is intentionally owned by `skills`), re-run `stow`, and restart/reload (`herdr server reload-config`, then `Ctrl+A` `Shift+R` inside Herdr).

### Updating an existing machine

```bash
cd ~/dots   # or ~/code/dotfiles/dots
git pull
stow -R nvim herdr zsh btop claude   # add bin if ~/.local/bin/agent-bus isn't owned by skills
exec zsh
herdr server reload-config           # then press Ctrl+A Shift+R inside Herdr
```

### Claude Code alongside another config

The `claude` package only adds `~/.claude/rules/agent-bus.md`. Claude Code loads every `~/.claude/rules/*.md` file on top of `~/.claude/CLAUDE.md`, so this package doesn't own `CLAUDE.md` or `settings.json`. You can stow it next to a private or machine-specific Claude config without conflicts.

If another repo also adds files to `~/.claude/rules`, create the folder first (`mkdir -p ~/.claude/rules`) so stow links each file on its own instead of linking the whole folder to this repo.

## Requirements

- **Neovim >= 0.12** — the config tracks the `main` branch of nvim-treesitter, which dropped 0.11 support
- **tree-sitter-cli >= 0.26**, a C compiler, `curl` and `tar` — nvim-treesitter `main` compiles parsers with `tree-sitter build`. Distro packages are often too old; grab the binary from the [tree-sitter releases](https://github.com/tree-sitter/tree-sitter/releases) if so
- **zsh** with [oh-my-zsh](https://ohmyz.sh/) plus the `zsh-autosuggestions` and `zsh-syntax-highlighting` custom plugins, `fzf`, `zoxide`
- **herdr** ([`herdrdev/herdr`](https://github.com/herdrdev/herdr)) — primary terminal multiplexer across home (Arch) and work (WSL): `curl -fsSL https://herdr.dev/install.sh | sh`
- **tmux** (fallback/rollback) with [tpm](https://github.com/tmux-plugins/tpm) cloned to `~/.tmux/plugins/tpm`, and [gitmux](https://github.com/arl/gitmux) in `~/go/bin` for the status bar

Machine-specific shell config goes in `~/.zshrc.local` (sourced last) and secrets in `~/.zshenv.local`; neither is tracked. Templates for both live in `zsh/` (`.zshrc.local.example`, `.zshenv.example`). If a setting isn't wanted on every machine, put it in the local file and document it in the template rather than the shared config.

### Smart Herdr Sessions (`herdr-smart`)

`bin/.local/bin/herdr-smart` launches the primary Herdr workspace consistently across machines:
- Guards against nested Herdr sessions (`HERDR_ENV=1`) and clears any inherited `$TMUX` variable.
- Attaches to or creates the session named by `$HERDR_SESSION_NAME` (default: `default`).
- **Arch Linux**: Launched via Hyprland keybind (`SUPER+Return`).
- **WSL (Windows Alacritty)**: Add the `herdr-smart` block from `zsh/.zshrc.local.example` to `~/.zshrc.local` so every new Alacritty window enters Herdr automatically.

### Theme & WSL Sync Notes (Dark Nord)

- **Shared palette**: `herdr`, `nvim` (`gbprod/nord.nvim` + `lualine` `auto`), `alacritty`, and `btop` (`nord.theme`, `theme_background = false`) all use Nord Frost accents with a deeper `#161920` Polar Night background.
- **Zsh vi-mode cursor**: Uses oh-my-zsh `vi-mode`'s cursor switching (`VI_MODE_SET_CURSOR=true`: steady beam in insert mode, steady block in normal/visual mode) with the default `robbyrussell` prompt and `RPS1` cleared. Reload with `exec zsh`.
- **First launch on a synced machine**:
  - Opening `nvim` after pulling will auto-install `gbprod/nord.nvim` via `lazy.nvim` (requires git + internet once).
  - Reloading an already-running Herdr session requires both `herdr server reload-config` and pressing `Ctrl+A` `Shift+R` inside the attached Herdr client (or detaching with `Ctrl+A` `d` and reattaching).
- **Alacritty on Windows (WSL)**: Windows Alacritty imports the shared config straight from the WSL repo, so theme/font size/padding stay in sync; only Windows-specific bits live in `%APPDATA%\alacritty\alacritty.toml`:
  ```toml
  [general]
  import = ["//wsl.localhost/Ubuntu/home/jd/dots/alacritty/.config/alacritty/alacritty.toml"]

  [terminal.shell]
  program = "C:\\Windows\\System32\\wsl.exe"
  args = ["-d", "Ubuntu", "--cd", "~"]

  # Windows only has the "Mono" variant of JetBrainsMono Nerd Font installed
  [font]
  normal = { family = "JetBrainsMono Nerd Font Mono", style = "Regular" }
  bold = { family = "JetBrainsMono Nerd Font Mono", style = "Bold" }
  italic = { family = "JetBrainsMono Nerd Font Mono", style = "Italic" }
  ```
  Don't `stow alacritty` inside WSL (nothing there reads it). Herdr still starts via the `herdr-smart` block in `~/.zshrc.local`.
- **Herdr scrollback copy (`Ctrl+A` `Shift+Y`)**: `herdr/.config/herdr/config.toml` binds `prefix+shift+y` to copy the focused pane's full unwrapped scrollback to the system clipboard. It uses `clip-copy` if installed, or falls back directly to `win32yank` / `win32yank.exe` (UTF-8 safe, recommended on WSL), `wl-copy` (Wayland), `xclip`/`xsel` (X11), or `clip.exe`.
- **Herdr toasts & sounds on WSL**: the shared `herdr/.config/herdr/config.toml` sets `[ui.toast] delivery = "system"` (Herdr runs `notify-send`, which reaches `swaync` on Arch). WSL2 has no Linux notification daemon, so the `.zshrc.local` block from `zsh/.zshrc.local.example` generates an untracked `~/.config/herdr/config.wsl.toml` (the shared config with `delivery = "herdr"` for in-app toasts) on each shell start and points `HERDR_CONFIG_PATH` at it; restart Herdr (`herdr server stop`, then a new tab) after first adding it. Agent done/needs-input sounds need an mp3 player: `sudo apt install mpg123` (it plays through WSLg's PulseAudio server; failures show in `~/.config/herdr/herdr-client.log`).

*(Note: My complete Arch Linux desktop setup, including Wayland, Hyprland, and system scripts, is maintained in a separate private repository where this `dots` repo is pulled in as a submodule).*
