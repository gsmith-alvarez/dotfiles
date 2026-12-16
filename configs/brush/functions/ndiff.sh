# shellcheck shell=bash
# ndiff - Diff current NixOS generation against a previous one (default: last)

ndiff() {
    local cur="/nix/var/nix/profiles/system"
    local prev=""

    if [[ ${1:-} =~ ^[0-9]+$ ]]; then
        prev="/nix/var/nix/profiles/system-$1-link"
    else
        local cur_target cur_link
        cur_target="$(readlink "$cur")"
        if [[ "$cur_target" == /* ]]; then
            cur_link="$cur_target"
        else
            cur_link="$(dirname "$cur")/$cur_target"
        fi

        local link
        while IFS= read -r link; do
            [[ "$link" == "$cur_link" ]] && continue
            prev="$link"
        done < <(find /nix/var/nix/profiles -maxdepth 1 -name 'system-*-link' 2>/dev/null | sort -V)
    fi

    if [[ ! -d "$prev" ]]; then
        echo "ndiff: no previous generation found" >&2
        return 1
    fi

    nvd diff "$prev" "$cur"
}
