# shellcheck shell=bash
# Loaded by interactive non-login shells and sourced by ~/.bash_profile.

if [[ -r /etc/bashrc ]]; then
    # shellcheck disable=SC1091
    source /etc/bashrc
fi

if [[ -r "/etc/profiles/per-user/$USER/etc/profile.d/hm-session-vars.sh" ]]; then
    # shellcheck disable=SC1090
    source "/etc/profiles/per-user/$USER/etc/profile.d/hm-session-vars.sh"
fi

if [[ -r "/etc/profiles/per-user/$USER/etc/profile.d/command-not-found.sh" ]]; then
    # shellcheck disable=SC1090
    source "/etc/profiles/per-user/$USER/etc/profile.d/command-not-found.sh"
fi

if [[ -r "$HOME/.cargo/env" ]]; then
    # shellcheck disable=SC1091
    source "$HOME/.cargo/env"
fi

case ":$PATH:" in
    *":$HOME/.cargo/bin:"*) ;;
    *) PATH="$HOME/.cargo/bin:$PATH" ;;
esac
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) PATH="$HOME/.local/bin:$PATH" ;;
esac
export PATH

export EDITOR="nvim"
export VISUAL="nvim"
export NH_FLAKE="$HOME/dotfiles"

if [[ $- == *i* ]]; then
    set -o vi

    HISTCONTROL="ignoreboth:erasedups"
    HISTSIZE=10000
    HISTFILESIZE=20000
    shopt -s histappend
    shopt -s autocd
    shopt -s globstar histverify nocaseglob cdspell dirspell

    if command -v starship >/dev/null 2>&1; then
        eval "$(starship init bash)"
    fi

    if command -v fzf >/dev/null 2>&1; then
        eval "$(fzf --bash)"

        export FZF_DEFAULT_OPTS="--height=50% --layout=reverse --border=rounded --margin=1 --padding=1 --info=inline-right --color=border:#6c7086,header:#fab387,info:#cba6f7,pointer:#f5e0dc,prompt:#cba6f7,hl:#f38ba8,hl+:#f38ba8 --walker-skip .git,node_modules,target,.cache,dist,.next --bind 'ctrl-b:preview-half-page-up,ctrl-d:preview-half-page-down'"
        export FZF_CTRL_T_OPTS="--preview 'if [ -d {} ]; then eza --tree --color=always {} | head -200; else bat -n --color=always --line-range :500 {}; fi' --bind '?:toggle-preview,ctrl-y:execute-silent(echo -n {} | wl-copy)+abort' --preview-window 'right:60%'"
        export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always {} | head -200' --bind 'ctrl-y:execute-silent(echo -n {} | wl-copy)+abort' --preview-window 'right:60%'"
    fi

    if command -v zoxide >/dev/null 2>&1; then
        eval "$(zoxide init bash --cmd cd)"
    fi

    if command -v atuin >/dev/null 2>&1; then
        eval "$(atuin init bash)"
    fi

    if command -v direnv >/dev/null 2>&1; then
        eval "$(direnv hook bash)"
    fi

    if command -v uvx >/dev/null 2>&1; then
        eval "$(uvx --generate-shell-completion bash)"
    fi

    if command -v navi >/dev/null 2>&1; then
        eval "$(navi widget bash)"
    fi

    bind -x '"\C-y":"y"'
    bind -x '"\C-f":"sgrep"'
fi

for f in "$HOME/.config/brush/functions/"*.sh; do
    if [[ -r "$f" ]]; then
        # shellcheck disable=SC1090
        source "$f"
    fi
done
unset f

# Aliases (defined after /etc/bashrc so eza overrides system ls/ll aliases)
alias cat='bat'
alias man='batman'
alias find='fd'
alias cp='rsync -avhP --info=progress2'
alias scp='rsync -avhzP --info=progress2'
alias rm='rip'
alias rmd='command rm -rf'
alias df='duf'
alias du='dust'
alias mv='mv -i'
alias mkdir='mkdir -p'
alias v='nvim'
alias ch='stash list | fzf | stash decode | wl-copy'
alias cnavi='navi --cheatsh'
alias gd='git diff'
alias lsblk='lsblk -e 7 -o NAME,FSTYPE,SIZE,LABEL,MOUNTPOINT,UUID'

# Nix
alias nsw='nh os switch'
alias nrb='nh os boot'
alias ncu='nix flake update --flake ~/dotfiles'
alias ncl='nh clean all'
alias nq='nix-shell -p'

# eza - ls
if command -v eza >/dev/null 2>&1; then
    alias eza='eza --icons --hyperlink --group-directories-first'
    alias ls='eza'
    alias ll='eza -lh --grid'
    alias la='eza -a'
    alias tree='eza --tree'
fi

# Navigation (Fish built-in parity)
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias -- -='cd -'
if command -v xdg-open >/dev/null 2>&1; then
    alias open='xdg-open'
fi

# Functions
alias u='fnav up'
alias d='fnav down'
alias z='fnav zoxide'
alias sg='sgrep'

# Clipboard (`copy` is defined in functions/copy.sh with Wayland + OSC 52 fallback)
alias paste='wl-paste'

# bat-extras
alias bdiff='batdiff'
alias watch='batwatch'

# Python
alias uvr='uv run'
alias pytest='uv run pytest'

# RISC-V
alias rv-as='riscv64-unknown-linux-gnu-as'
alias rv-ld='riscv64-unknown-linux-gnu-ld'
alias rv-gcc='riscv64-unknown-linux-gnu-gcc'
alias rv-dump='riscv64-unknown-linux-gnu-objdump -d'

# TUIs
alias lg='lazygit'
alias ld='lazydocker'
alias lc='systemctl-tui'
alias li='isd'
alias lt='tailtui'
