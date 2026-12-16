# shellcheck shell=bash
# nfzf - Fuzzy find files and open in EDITOR
#
# USAGE:
#   nfzf            : Fuzzy search all files in current directory.
#                     Supports multi-select (TAB).
#                     Opens selection in Neovim/EDITOR.
#
# DEPENDENCIES:
#   fd, fzf, bat

nfzf() {
    local -a files=()
    mapfile -t files < <(fd --type f --hidden --exclude .git | fzf -m --preview="bat --color=always {}")
    if (( ${#files[@]} > 0 )); then
        "${EDITOR:-nvim}" "${files[@]}"
    fi
}
