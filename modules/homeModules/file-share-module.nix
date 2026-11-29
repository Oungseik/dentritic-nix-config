{ ... }:
{
  flake.homeModules.fileShare =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        rsync
        lazyrsync
        openssh
      ];
    };
}
