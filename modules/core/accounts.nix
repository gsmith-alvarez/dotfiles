{ pkgs, ... }:
{
  users.users.giovanni = {
    isNormalUser = true;
    description = "giovanni";
    extraGroups = [
      "networkmanager"
      "wheel"
      "audio"
      # USB access for MCU
      "dialout"
      "plugdev"
    ];

    shell = pkgs.brush;
  };
}
