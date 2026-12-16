# shellcheck shell=bash
# Loaded by login shells after /etc/profile.

if [[ -r "/etc/profiles/per-user/$USER/etc/profile.d/hm-session-vars.sh" ]]; then
    # shellcheck disable=SC1090
    source "/etc/profiles/per-user/$USER/etc/profile.d/hm-session-vars.sh"
fi

if [[ $- == *i* && -r "$HOME/.bashrc" ]]; then
    # shellcheck disable=SC1091
    source "$HOME/.bashrc"
fi
