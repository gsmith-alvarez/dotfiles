# shellcheck shell=bash
# fnav - Fuzzy navigate directories (up/down/zoxide)
#
# USAGE:
#   fnav            : Fuzzy search subdirectories (downwards)
#   fnav up / -u    : Fuzzy search parent directories (upwards)
#   fnav z / -z     : Fuzzy search zoxide frecency database
#   fnav <path>     : Standard cd but registers path with zoxide
#
# KEYBINDINGS (Inside FZF):
#   ctrl-h          : Toggle hidden files (down mode)
#   ctrl-g          : Toggle git-ignore / reload list (down/zoxide mode)
#
# DEPENDENCIES:
#   fd, fzf, zoxide, eza

fnav() {
    local mode="down"
    local has_eza=0
    if command -v eza >/dev/null 2>&1; then
        has_eza=1
    fi

    if (( $# > 0 )); then
        case "$1" in
            up|-u|--up)
                mode="up"
                ;;
            down|-d|--down)
                mode="down"
                ;;
            zoxide|z|-z|--zoxide)
                mode="zoxide"
                ;;
            *)
                if [[ -d "$1" ]]; then
                    zoxide add "$1"
                    cd "$1" || return 1
                    return
                fi
                echo "Usage: fnav [up|down|zoxide] OR fnav <path>" >&2
                return 1
                ;;
        esac
    fi

    local target=""
    local preview_cmd="ls -R --color=always {}"
    if (( has_eza == 1 )); then
        preview_cmd="eza --tree --level=2 --icons --color=always --group-directories-first {}"
    fi

    if [[ "$mode" == "up" ]]; then
        local -a dirs=()
        local current_dir="$PWD"
        while [[ "$current_dir" != "/" ]]; do
            current_dir="$(dirname "$current_dir")"
            dirs+=("$current_dir")
        done

        if (( ${#dirs[@]} == 0 )); then
            echo "Already at root directory."
            return
        fi

        target="$(printf '%s\n' "${dirs[@]}" | fzf --tac --height=50% --popup=50% --layout=reverse \
            --prompt="parent> " \
            --preview="$preview_cmd" \
            --preview-window="right:60%" \
            --no-track)"

    elif [[ "$mode" == "down" ]]; then
        # shellcheck disable=SC2016
        target="$(fd --type d --exclude .git . | fzf --height=50% --popup=50% --layout=reverse --id-nth 1 \
            --prompt="subdir> " \
            --preview="$preview_cmd" \
            --preview-window="right:60%" \
            --bind 'ctrl-h:transform:[ "$FZF_PROMPT" = "subdir (hidden)> " ] &&
                echo "change-prompt(subdir> )+reload(fd --type d --exclude .git .)" ||
                echo "change-prompt(subdir (hidden)> )+reload(fd --type d --hidden --exclude .git .)"' \
            --bind 'ctrl-g:transform:[ "$FZF_PROMPT" = "subdir (no-ignore)> " ] &&
                echo "change-prompt(subdir> )+reload(fd --type d --exclude .git .)" ||
                echo "change-prompt(subdir (no-ignore)> )+reload(fd --type d --hidden --no-ignore --exclude .git .)"')"

    elif [[ "$mode" == "zoxide" ]]; then
        local current_dir="${PWD%/}"
        target="$(zoxide query -l 2>/dev/null | awk -v d="$current_dir" '$0 != d && $0 != d"/"' | fzf --height=50% --popup=50% --layout=reverse --id-nth 1 \
            --prompt="zoxide> " \
            --preview="$preview_cmd" \
            --preview-window="right:60%" \
            --bind "ctrl-g:reload(zoxide query -l)" \
            --no-track)"
    fi

    if [[ -n "$target" ]]; then
        zoxide add "$target"
        cd "$target" || return 1
    fi
}
