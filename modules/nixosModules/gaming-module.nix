{ ... }:
{
  flake.nixosModules.gaming = {
    boot.kernelModules = [ "ntsync" ];

    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };
    programs.gamemode.enable = true;
  };
}
