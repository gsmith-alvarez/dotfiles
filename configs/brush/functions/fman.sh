# shellcheck shell=bash
# fman - Fuzzy find man pages and view with batman
#
# USAGE:
#   fman            : Interactively search and preview all system man pages
#   fman <page>     : Open a specific man page directly via batman
#
# DEPENDENCIES:
#   fzf, batman (from bat-extras)

fman() {
    if (( $# > 0 )); then
        batman "$@"
        return
    fi

    local selected
    selected="$(man -k . | fzf --reverse --height=80% \
        --prompt="man> " \
        --preview="batman {1}" \
        --preview-window="right:60%")"

    if [[ -n "$selected" ]]; then
        local manpage="${selected%% *}"
        batman "$manpage"
    fi
}
