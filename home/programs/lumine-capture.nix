{
  config,
  lib,
  pkgs,
  ...
}:
{
  # LumineCapture owns tools.toml and replaces it on save, so it cannot be a symlink.
  home.activation.disableLumineMagnifier = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.runtimeShell} -c '
      set -eu
      file="$1/LumineCapture/tools.toml"
      mkdir -p "$(dirname "$file")"
      tmp=$(mktemp "''${file}.XXXXXX")
      trap ${"'\\''"}rm -f "$tmp"${"'\\''"} EXIT
      if [ -f "$file" ]; then
        ${pkgs.gawk}/bin/awk ${"'\\''"}
          !section && /^[[:space:]]*\[/ {
            if (!written) print "magnifier = false"
            section = 1
          }
          !section && /^[[:space:]]*magnifier[[:space:]]*=/ {
            if (!written) print "magnifier = false"
            written = 1
            next
          }
          { print }
          END { if (!written && !section) print "magnifier = false" }
        ${"'\\''"} "$file" > "$tmp"
      else
        printf "%s\n" "magnifier = false" > "$tmp"
      fi
      mv -f "$tmp" "$file"
    ' -- ${lib.escapeShellArg config.xdg.stateHome}
  '';
}
