{ config, ... }:
let
  links = import ../lib/out-of-store.nix {
    root = "${config.home.homeDirectory}/dotfiles/configs";
    inherit (config.lib.file) mkOutOfStoreSymlink;
    # Replace an existing unmanaged file; this does not resolve competing module definitions.
    overrides.".bashrc".force = true;
    overrides.".bash_profile".force = true;
  };
in
{
  xdg.configFile =
    (links [
      "ghostty"
      "brush"
      "nvim"
      "atuin"
      "bat"
      "btop"
      "direnv"
      "lazygit"
      "navi"
      "niri/config.kdl"
      "noctalia/config.toml"
      "spotify-player"
      "starship.toml"
      "fastfetch"
      "fetch"
      "OpenTabletDriver"
      "topgrade.toml"
      "wayscriber"
    ])
    // (links {
      "LumineCapture/config.toml" = "lumine-capture/config.toml";
    });

  home.file =
    (links [
      ".gitconfig"
      ".gitignore_global"
    ])
    // (links {
      ".bashrc" = "brush/bashrc.sh";
      ".bash_profile" = "brush/bash_profile.sh";
      ".omp/agent/mcp.json" = "omp/mcp.json";
    });
  xdg.dataFile = links {
    "easyeffects/output/easyeffectpreset.json" = "easy-effects/easyeffectpreset.json";
    "easyeffects/input/Shure SM7B.json" = "easy-effects/Shure SM7B.json";
  };
}
