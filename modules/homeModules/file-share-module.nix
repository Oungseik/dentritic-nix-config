{ ... }:
{
  flake.homeModules.fileShare =
    { config, pkgs, ... }:
    let
      mountedImages = "${config.home.homeDirectory}/mnt/**/*.{avif,bmp,gif,heic,heif,ico,jpe,jpeg,jpg,jxl,png,svg,tif,tiff,webp}";
    in
    {
      home.packages = with pkgs; [
        rsync
        lazyrsync
        openssh
        sshfs
      ];

      programs.yazi = {
        plugins = { inherit (pkgs.yaziPlugins) sshfs mime-ext; };
        settings.plugin = {
          prepend_fetchers = [
            {
              url = mountedImages;
              run = "mime-ext.local";
              group = "mime";
              prio = "high";
            }
          ];
          prepend_preloaders = [
            {
              url = mountedImages;
              run = "noop";
            }
          ];
        };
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
