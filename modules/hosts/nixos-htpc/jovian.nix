{ inputs, ... }:
{
  configurations.nixos.nixos-htpc.module =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    {
      imports = [
        inputs.nyx.vendored.jovian.nixosModules.default
      ];
      # Jovian's defaults minus amd_iommu=off, which defeats nix-mineral's IOMMU hardening
      boot.kernelParams = [
        "amdgpu.lockup_timeout=5000,10000,10000,5000"
        "audit=0"
        "log_buf_len=4M"
        "ttm.pages_min=2097152"
      ];
      chaotic.mesa-git.extraPackages = [ pkgs.jovianPackages.gamescope-wsi ];
      home-manager.users.${config.my.user}.home.file = {
        # https://github.com/Jovian-Experiments/Jovian-NixOS/issues/460#issuecomment-3439375088
        ".local/share/Steam/.cef-enable-remote-debugging".text = "";
        "Desktop/Reboot-to-UEFI.desktop".source =
          (pkgs.makeDesktopItem {
            desktopName = "Reboot to UEFI";
            exec = "systemctl reboot --firmware-setup";
            icon = "system-reboot-symbolic";
            name = "Reboot-to-UEFI";
            startupNotify = false;
            terminal = false;
            type = "Application";
          })
          + "/share/applications/Reboot-to-UEFI.desktop";
        "Desktop/Return-to-Gaming-Mode.desktop".source =
          (pkgs.makeDesktopItem {
            desktopName = "Return to Gaming Mode";
            exec = "steamosctl switch-to-game-mode";
            icon = "steam";
            name = "Return-to-Gaming-Mode";
            startupNotify = false;
            terminal = false;
            type = "Application";
          })
          + "/share/applications/Return-to-Gaming-Mode.desktop";
        "Desktop/Switch-to-Irori.desktop".source =
          (pkgs.makeDesktopItem {
            desktopName = "Switch to Irori";
            exec = "steamosctl switch-to-desktop-mode irori-session.desktop";
            icon = "app.irori.Irori";
            name = "Switch-to-Irori";
            startupNotify = false;
            terminal = false;
            type = "Application";
          })
          + "/share/applications/Switch-to-Irori.desktop";
      };
      jovian = {
        decky-loader = {
          inherit (config.my) user;
          enable = true;
          stateDir = "/home/decky-loader"; # Fix Audio Loader
        };
        hardware.has.amd.gpu = true;
        steam = {
          inherit (config.my) user;
          enable = true;
          autoStart = true;
          desktopSession = "plasma";
          updater.splash = "jovian";
        };
        steamos = {
          enableDefaultCmdlineConfig = false;
          enableEarlyOOM = false; # Using systemd-oomd
          enableZram = false; # Conflicts with zswap
        };
      };
      # Gaming mode launches its own Steam; use the configured one so nixos-steam's switches, settings and launch shell apply there too
      nixpkgs.overlays = [
        (_: prev: {
          jovianPackages = prev.jovianPackages.overrideScope (
            _: jprev: {
              gamescope-session = jprev.gamescope-session.override { steam = config.programs.steam.package; };
            }
          );
        })
      ];
      preservation.preserveAt."/persist".directories = [ config.jovian.decky-loader.stateDir ];
      programs.steam = {
        package =
          lib.mkForce
            (import "${inputs.nixos-steam}/modules/client.nix" { inherit config lib pkgs; })
            .config.content.programs.steam.package;
        client.package = pkgs.jovianPackages.steam;
      };
      services = {
        displayManager.plasma-login-manager.enable = false; # Conflicts with Jovian
        pulseaudio.enable = lib.mkForce false;
      };
    };
}
