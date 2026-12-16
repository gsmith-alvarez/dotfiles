# shellcheck shell=bash
# y - Yazi wrapper that changes cwd on exit

y() {
    local tmp cwd
    tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"

    if [[ -f "$tmp" ]]; then
        cwd="$(cat -- "$tmp")"
        if [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
            builtin cd -- "$cwd" || return 1
            if command -v zoxide >/dev/null 2>&1; then
                zoxide add "$cwd"
            fi
        fi
        command rm -f -- "$tmp"
    fi
}
