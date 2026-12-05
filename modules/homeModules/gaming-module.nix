{ ... }:
{
  flake.homeModules.gaming =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        pcsx2
        # ppsspp
        # rpcs3
        bottles
      ];

      programs.lutris = {
        winePackages = [ pkgs.wineWow64Packages.stable ];
        defaultWinePackage = pkgs.wineWow64Packages.stable;
        extraPackages = [ pkgs.winetricks ];
      };
    };
}
