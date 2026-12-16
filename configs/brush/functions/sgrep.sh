# shellcheck shell=bash
# sgrep - Interactive Ripgrep (dynamic reloading engine)
#
# USAGE:
#   sgrep [pattern] : Starts in "Ripgrep Mode" (dynamic search).
#                     - Ctrl+F : Toggle between Ripgrep and Fuzzy search mode.
#                     - Enter  : Instantly replace process with Neovim at line.
#
# DEPENDENCIES:
#   ripgrep, fzf, bat, nvim

sgrep() {
    local tmpdir="${TMPDIR:-/tmp}"
    command rm -f "$tmpdir"/rg-fzf-{r,f}

    local fzf_editor="${EDITOR:-nvim}"
    local initial_query="${1:-}"
    local rg_cmd="rg --column --line-number --no-heading --color=always --smart-case"

    # shellcheck disable=SC2016
    fzf --ansi --disabled --query "$initial_query" --track --id-nth 1,2 \
        --bind "start:reload:$rg_cmd {q}" \
        --bind "change:reload:sleep 0.1; $rg_cmd {q} || true" \
        --bind 'ctrl-f:transform:[ "$FZF_PROMPT" = "fzf> " ] &&
            echo "rebind(change)+change-prompt(rg> )+disable-search+transform-query:echo \{q} > '"$tmpdir"'/rg-fzf-f; cat '"$tmpdir"'/rg-fzf-r" ||
            echo "unbind(change)+change-prompt(fzf> )+enable-search+transform-query:echo \{q} > '"$tmpdir"'/rg-fzf-r; cat '"$tmpdir"'/rg-fzf-f"' \
        --prompt="rg> " \
        --header="CTRL-F: Toggle Ripgrep / FZF mode" \
        --delimiter : \
        --preview 'bat --color=always {1} --highlight-line {2}' \
        --preview-window 'up,60%,border-bottom,+{2}+3/3,~3' \
        --bind "enter:become($fzf_editor +{2} {1})"
}
