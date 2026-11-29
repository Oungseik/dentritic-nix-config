{ ... }:
{
  flake.homeModules.fileShare =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        rsync
        lazyrsync
        openssh
        sshfs
      ];

      programs.yazi = {
        plugins.sshfs = pkgs.yaziPlugins.sshfs;
        initLua = ''
          require("sshfs"):setup()
        '';
        keymap.mgr.prepend_keymap = [
          {
            on = [
              "M"
              "s"
            ];
            run = "plugin sshfs -- menu";
            desc = "Open SSHFS menu";
          }
        ];
      };
    };
}
