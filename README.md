# Configurations in motion


This repository contains only the CLI and terminal-based tools that I take with me to every machine.

## Contents
- **Neovim** (`nvim/`)
- **Tmux** (`tmux/`)
- **Zsh** (`zsh/`)
- **Alacritty** (`alacritty/`)
- **Btop** (`btop/`)
- **Bin / Scripts** (`bin/`) - CLI utilities: `agent-bus` (cross-session agent messaging) and `tmux-smart` (smart session attach/spawn)
- **Claude Code** (`claude/`) - Multi-agent coordination instructions (as a rules file, safe to combine with another Claude config)

## Installation

This repository is designed to be managed with [GNU Stow](https://www.gnu.org/software/stow/).

```bash
# 1. Clone the repository
git clone https://github.com/junaid9pk/dots.git ~/dots
cd ~/dots

# 2. Stow the tools you want to use
stow nvim tmux zsh alacritty btop bin claude
```

### Claude Code alongside another config

The `claude` package only adds `~/.claude/rules/agent-bus.md`. Claude Code loads every `~/.claude/rules/*.md` file on top of `~/.claude/CLAUDE.md`, so this package doesn't own `CLAUDE.md` or `settings.json`. You can stow it next to a private or machine-specific Claude config without conflicts.

If another repo also adds files to `~/.claude/rules`, create the folder first (`mkdir -p ~/.claude/rules`) so stow links each file on its own instead of linking the whole folder to this repo.

## Requirements

- **Neovim >= 0.12** — the config tracks the `main` branch of nvim-treesitter, which dropped 0.11 support
- **tree-sitter-cli >= 0.26**, a C compiler, `curl` and `tar` — nvim-treesitter `main` compiles parsers with `tree-sitter build`. Distro packages are often too old; grab the binary from the [tree-sitter releases](https://github.com/tree-sitter/tree-sitter/releases) if so
- **zsh** with [oh-my-zsh](https://ohmyz.sh/) plus the `zsh-autosuggestions` and `zsh-syntax-highlighting` custom plugins, `fzf`, `zoxide`
- **tmux** with [tpm](https://github.com/tmux-plugins/tpm) cloned to `~/.tmux/plugins/tpm`, and [gitmux](https://github.com/arl/gitmux) in `~/go/bin` for the status bar

Machine-specific shell config goes in `~/.zshrc.local` (sourced last) and secrets in `~/.zshenv.local`; neither is tracked. Templates for both live in `zsh/` (`.zshrc.local.example`, `.zshenv.example`). If a setting isn't wanted on every machine, put it in the local file and document it in the template rather than the shared config.

### Smart Tmux Sessions (`tmux-smart`)

`bin/.local/bin/tmux-smart` manages tmux sessions cleanly across terminal windows:
- Reconnects to the first unattached tmux session if one exists.
- If all sessions are currently attached (or none exist), starts a fresh session.
- Pass an optional session name (`tmux-smart <name>`) to attach or create a named project session.
- **Arch Linux**: Launched directly via Hyprland keybind (`alacritty -e tmux-smart`).
- **WSL / Windows Terminal**: Put `exec tmux-smart` inside `~/.zshrc.local` so every new tab automatically connects to an available session or creates its own.

*(Note: My complete Arch Linux desktop setup, including Wayland, Hyprland, and system scripts, is maintained in a separate private repository where this `dots` repo is pulled in as a submodule).*
