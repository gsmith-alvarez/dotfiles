# shellcheck shell=bash
# copy - Copy stdin or arguments to clipboard (wl-copy on Wayland, OSC 52 over SSH/TTY)

copy() {
    if [[ -n "${WAYLAND_DISPLAY:-}" ]] && command -v wl-copy >/dev/null 2>&1; then
        wl-copy "$@"
        return
    fi

    local encoded tty_target=""
    if (( $# > 0 )); then
        encoded="$(printf '%s' "$*" | base64 -w 0)"
    else
        encoded="$(base64 -w 0)"
    fi

    if [[ -w /dev/tty ]]; then
        tty_target="/dev/tty"
    elif [[ -t 1 ]]; then
        tty_target="/dev/fd/1"
    else
        printf 'copy: WAYLAND_DISPLAY is unset and no terminal is available for OSC 52\n' >&2
        return 1
    fi

    if [[ -n "${TMUX:-}" ]]; then
        printf '\033Ptmux;\033\033]52;c;%s\a\033\134' "$encoded" >"$tty_target"
    else
        printf '\033]52;c;%s\a' "$encoded" >"$tty_target"
    fi
}
