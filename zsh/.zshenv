# Default editor (set here so daemons/multiplexers like herdr inherit it)
export EDITOR=nvim

# rclone remotes — secrets go in ~/.zshenv.local, not here
[ -f ~/.zshenv.local ] && source ~/.zshenv.local
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# Inherit Wayland socket when launched from a pre-graphical daemon (e.g. herdr/cao-server)
if [ -z "${WAYLAND_DISPLAY:-}" ] && [ -n "${XDG_RUNTIME_DIR:-}" ]; then
    for _w in wayland-1 wayland-0; do
        [ -S "$XDG_RUNTIME_DIR/$_w" ] && export WAYLAND_DISPLAY="$_w" && break
    done
    unset _w
fi
