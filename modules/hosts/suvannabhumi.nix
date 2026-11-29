{ inputs, self, ... }:
{
  flake.nixosConfigurations.suvannabhumi = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.suvannabhumi
      self.nixosModules.sharedHost
      self.nixosModules.desktop
      self.nixosModules.sddm
      self.nixosModules.niri
      self.nixosModules.gaming
      self.nixosModules.waydroid
      self.nixosModules.networking
      self.nixosModules.vpn
    ];
  };

  flake.nixosModules.suvannabhumi =
    {
      config,
      pkgs,
      lib,
      modulesPath,
      ...
    }:
    {
      system.stateVersion = "27.05";
      networking.hostName = "suvannabhumi";
      networking.firewall.interfaces.wlp194s0.allowedTCPPorts = [ 22 ];

      services.udev.extraHwdb = ''
        battery:BAT0:*:dmi:*:pvrThinkPadE16Gen4:*
         CHARGE_LIMIT=75,80
      '';

      services.udev.extraRules = ''
        ACTION=="add|change", SUBSYSTEM=="power_supply", KERNEL=="AC|BAT0", RUN+="${pkgs.systemd}/bin/systemctl --no-block restart sync-plugged-in-profile.service"
      '';

      systemd.services.sync-plugged-in-profile = {
        description = "Update the ThinkPad power profile from AC and battery status";
        wantedBy = [ "power-profiles-daemon.service" ];
        bindsTo = [ "power-profiles-daemon.service" ];
        after = [ "power-profiles-daemon.service" ];
        startLimitIntervalSec = 0;
        serviceConfig = {
          Type = "oneshot";
          # Starting the hold can pull in the daemon and its wants again.
          RemainAfterExit = true;
        };
        script = ''
          action=stop
          if read -r online < /sys/class/power_supply/AC/online && [[ "$online" == 1 ]] &&
             read -r status < /sys/class/power_supply/BAT0/status; then
            case "$status" in
              "Not charging"|Full) action=start ;;
            esac
          fi
          exec ${pkgs.systemd}/bin/systemctl --no-block "$action" plugged-in-performance.service
        '';
      };

      systemd.services.plugged-in-performance = {
        description = "Hold Performance while the ThinkPad is plugged in and the battery is idle";
        bindsTo = [ "power-profiles-daemon.service" ];
        after = [ "power-profiles-daemon.service" ];
        startLimitIntervalSec = 0;
        serviceConfig.ExecStart = "${pkgs.power-profiles-daemon}/bin/powerprofilesctl launch --profile performance --reason 'Plugged in' --appid plugged-in-performance ${pkgs.coreutils}/bin/sleep infinity";
      };

      specialisation.latest-kernel.configuration.boot.kernelPackages = pkgs.linuxPackages_latest;

      users.users.oung = {
        isNormalUser = true;
        description = "Oung Seik Nyan";
        shell = pkgs.zsh;
        extraGroups = [
          "networkmanager"
          "wheel"
          "docker"
          "i2c"
        ];
      };

      # ---- BEGIN hardware-configuration.nix ----
      imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

      boot.initrd.availableKernelModules = [
        "nvme"
        "xhci_pci"
        "thunderbolt"
        "usb_storage"
        "sd_mod"
      ];
      boot.initrd.kernelModules = [ ];
      boot.kernelModules = [ "kvm-amd" ];
      boot.extraModulePackages = [ ];

      fileSystems."/" = {
        device = "/dev/disk/by-uuid/9f59595c-fb70-4fb3-b653-f56094feeb74";
        fsType = "ext4";
      };

      fileSystems."/boot" = {
        device = "/dev/disk/by-uuid/C1A0-D4A5";
        fsType = "vfat";
        options = [
          "fmask=0077"
          "dmask=0077"
        ];
      };

      swapDevices = [ { device = "/dev/disk/by-uuid/98fb9b75-a66c-4272-94a9-f9a91bd3ffde"; } ];

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    };
}
