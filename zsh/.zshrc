export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="robbyrussell"

# CASE_SENSITIVE="true"
# HYPHEN_INSENSITIVE="true"

zstyle ':omz:update' mode auto

# for vim mode
export KEYTIMEOUT=1
bindkey -v

plugins=(git vi-mode zsh-autosuggestions zsh-syntax-highlighting)


source $ZSH/oh-my-zsh.sh

# Turn the left prompt arrow itself into the vi-mode indicator (no RPROMPT).
INSERT_MODE_INDICATOR="%(?:%{$fg_bold[green]%}%1{❯%}:%{$fg_bold[red]%}%1{❯%})"
MODE_INDICATOR="%{$fg_bold[cyan]%}%1{❮%}"
RPS1=""
PROMPT='$(vi_mode_prompt_info)  %{$fg[cyan]%}%c%{$reset_color%} $(git_prompt_info)'

export EDITOR=nvim

# opencode
export PATH="$HOME/.opencode/bin:$PATH"

# System update alias
if command -v pacman &> /dev/null; then
    alias sysup="sudo pacman -Syu --noconfirm && yay -Syu --noconfirm"
elif command -v apt &> /dev/null; then
    alias sysup="sudo apt update && sudo apt upgrade -y"
fi

# Local CLI executables
export PATH="$HOME/.local/bin:$PATH"

# Launch a CAO supervisor session in the current repository.
# Override CAO_DEFAULT_AGENT in ~/.zshrc.local (e.g. work_supervisor on work laptop).
brain() {
    local agent="${CAO_DEFAULT_AGENT:-home_supervisor}"
    local session
    session="$(basename "$PWD")"
    if [[ $# -gt 0 && "$1" != -* ]]; then
        session="$1"
        shift
    fi

    # Fallback for environments without a cao-server systemd service (e.g. WSL).
    if ! cao session list >/dev/null 2>&1; then
        nohup cao-server >/tmp/cao-server.log 2>&1 &!
        local i
        for (( i = 0; i < 10; i++ )); do
            cao session list >/dev/null 2>&1 && break
            sleep 0.2
        done
    fi

    # Inside Herdr with the herdr backend, launching normally tries to exec a nested
    # `herdr` client on attach; launch --headless and focus the workspace instead.
    local extra_args=()
    local auto_focus=0
    local herdr_session=""
    if [[ "${HERDR_ENV:-}" == "1" ]] && [[ "$(cao config get terminal.backend 2>/dev/null | tr -d '"')" == "herdr" ]]; then
        local has_headless_or_help=0
        local arg
        for arg in "$@"; do
            case "$arg" in
                --headless|-h|--help) has_headless_or_help=1; break ;;
            esac
        done
        if (( ! has_headless_or_help )); then
            extra_args+=(--headless)
            auto_focus=1
            herdr_session="$(cao config get terminal.herdr_session 2>/dev/null | tr -d '"')"
            herdr_session="${herdr_session:-default}"
        fi
    fi

    cao launch \
        --agents "$agent" \
        --session-name "$session" \
        --working-directory "$PWD" \
        "${extra_args[@]}" \
        "$@" || return $?

    if (( auto_focus )); then
        local wid
        wid="$(herdr --session "$herdr_session" workspace list 2>/dev/null | python3 -c '
import json, sys
target = sys.argv[1]
data = json.load(sys.stdin)
for ws in data.get("result", {}).get("workspaces", []):
    if ws.get("label") in (target, f"cao-{target}"):
        print(ws["workspace_id"])
        break
' "$session" 2>/dev/null)"
        [[ -n "$wid" ]] && herdr --session "$herdr_session" workspace focus "$wid" >/dev/null 2>&1
    fi
}

# fzf integration (Fuzzy finder)
if command -v fzf &> /dev/null; then
    source <(fzf --zsh)
fi

# zoxide integration (Smart cd)
if command -v zoxide &> /dev/null; then
    eval "$(zoxide init zsh)"
fi

# Accept autosuggestions in vi insert mode
bindkey '^f' forward-char
bindkey '^e' end-of-line

# Tailscale Exit Node Toggle (Zuwayer's PC)
alias vpn-on='sudo tailscale set --exit-node=100.76.23.30'
alias vpn-off='sudo tailscale set --exit-node='

# uv / uvx installer environment
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

# Machine-specific overrides, not tracked in dots. Keep this last: it may
# override anything above, and its `exec herdr-smart` needs ~/.local/bin on PATH.
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
