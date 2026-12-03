{ ... }:
{
  flake.homeModules.desktop = { pkgs, lib, ... }: {
    home.packages = with pkgs; [
      ddcutil
      superfile
      wl-clipboard
    ];

    services = {
      polkit-gnome.enable = lib.mkDefault true;
      udiskie = {
        enable = true;
        tray = "never";
      };
    };
  };
}
