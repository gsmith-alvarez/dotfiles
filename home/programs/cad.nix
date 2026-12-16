{
  pkgs,
  inputs,
  ...
}:
let
  sources = pkgs.callPackage ../../_sources/generated.nix { };

  freecadCatppuccinHook = pkgs.writeShellScript "freecad-catppuccin-hook" ''
    data_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/FreeCAD"
    mkdir -p "$data_dir/Mod" "$data_dir/Gui/Stylesheets/overlay"
    ln -sfn "${sources.freecad-catppuccin.src}" "$data_dir/Mod/CatppuccinTheme"
    ln -sfn "${sources.freecad-catppuccin.src}/CatppuccinNights/CatppuccinNights.qss" \
      "$data_dir/Gui/Stylesheets/CatppuccinNights.qss"
    ln -sfn "${sources.freecad-catppuccin.src}/CatppuccinNights/overlay/CatppuccinNights_Overlay.qss" \
      "$data_dir/Gui/Stylesheets/overlay/CatppuccinNights_Overlay.qss"
  '';

  freecadWithPlugins = pkgs.freecad.customize {
    modules = [
      sources.freecad-fasteners.src
      sources.freecad-sheetmetal.src
      sources.freecad-curves.src
      sources.freecad-gears.src
      sources.freecad-kicadstepup.src
      sources.freecad-lattice2.src
      sources.freecad-catppuccin.src
    ];
    userCfg = "${sources.freecad-catppuccin.src}/CatppuccinNights/CatppuccinNights.cfg";
    makeWrapperFlags = [
      "--run"
      "${freecadCatppuccinHook}"
    ];
  };

  mkPcmAddon =
    name: src:
    pkgs.lib.makeOverridable (
      {
        addonPath ? "addon.zip",
        ...
      }:
      pkgs.runCommand "kicadaddon-${name}" { } ''
        mkdir -p "$out"
        ln -s ${src} "$out/${addonPath}"
      ''
    ) { };

  kicadBase = pkgs.kicad.override {
    addons = [
      pkgs.kicadAddons.kikit
      pkgs.kicadAddons.kikit-library
      (mkPcmAddon "interactive-html-bom" sources.kicad-ibom.src)
      (mkPcmAddon "jlc-fabrication-toolkit" sources.kicad-jlc-plugin.src)
      (mkPcmAddon "board2pdf" sources.kicad-board2pdf.src)
    ];
  };

  kicadCatppuccinHook = pkgs.writeShellScript "kicad-catppuccin-hook" ''
    colors_dir="''${XDG_CONFIG_HOME:-$HOME/.config}/kicad/10.0/colors"
    mkdir -p "$colors_dir"
    for f in "${sources.catppuccin-kicad.src}"/colors/*.json; do
      ln -sfn "$f" "$colors_dir/$(basename "$f")"
    done
  '';

  kicadWithPlugins = pkgs.symlinkJoin {
    name = "${kicadBase.name}-with-themes";
    paths = [ kicadBase ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      for exe in kicad pcbnew eeschema; do
        if [ -e "$out/bin/$exe" ] && [ -L "$out/bin/$exe" ]; then
          target="$(readlink -f "$out/bin/$exe")"
          rm "$out/bin/$exe"
          makeWrapper "$target" "$out/bin/$exe" --run "${kicadCatppuccinHook}"
        fi
      done
    '';
    inherit (kicadBase) meta;
  };

  betterspicePkg = inputs.betterspice.packages.${pkgs.stdenv.hostPlatform.system}.betterspice;

  betterspiceKicadPluginSrc = pkgs.fetchurl {
    url = "https://github.com/arwidcool/BetterSPICE/releases/download/kicad-plugin-1.0.0/com.bspicesim.open-in-betterspice-1.0.0.zip";
    hash = "sha256-rNwYoudVBgKUDfv7Ou9+d+lP21F3mSVImd/govGJ6MY=";
  };

  betterspiceKicadPython = pkgs.python3.withPackages (ps: [ ps.kicad-python ]);

  # KiCad 10 discovers IPC plugins (plugin.json) in ~/.local/share/kicad/10.0/plugins/, not
  # nixpkgs' legacy scripting/plugins/ addons path. Switching runtime.type from "python" to "exec"
  # uses nixpkgs' kicad-python directly instead of KiCad pip-installing into a runtime venv.
  betterspiceKicadPlugin =
    pkgs.runCommand "kicad-plugin-open-in-betterspice-1.0.0"
      {
        nativeBuildInputs = [
          pkgs.unzip
          pkgs.jq
        ];
      }
      ''
        mkdir -p "$out"
        unzip -q ${betterspiceKicadPluginSrc} 'plugins/*' -d "$TMPDIR"
        cp -r "$TMPDIR"/plugins/* "$out/"
        rm -f "$out/requirements.txt"

        jq '.runtime = { type: "exec" } | .actions |= map(.entrypoint = "open-in-betterspice")' \
          "$out/plugin.json" > "$out/plugin.json.tmp"
        mv "$out/plugin.json.tmp" "$out/plugin.json"

        cat > "$out/open-in-betterspice" <<'EOF'
        #!${pkgs.runtimeShell}
        unset PYTHONPATH
        export BETTERSPICE_HOME="''${BETTERSPICE_HOME:-${betterspicePkg}/bin}"
        exec ${betterspiceKicadPython}/bin/python3 "${placeholder "out"}/open_in_betterspice.py" "$@"
        EOF
        chmod +x "$out/open-in-betterspice"
      '';
in
{
  home.packages = [
    freecadWithPlugins
    kicadWithPlugins
    betterspicePkg
  ];

  xdg.dataFile."kicad/10.0/plugins/com_bspicesim_open-in-betterspice" = {
    source = betterspiceKicadPlugin;
    recursive = true;
  };
}
