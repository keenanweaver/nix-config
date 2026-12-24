{ self, inputs, ... }:
{
  flake.modules.nixos.moonshine =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.moonshine.nixosModules.default ];
      assertions = self.lib.mkFactAssertions config [
        "lanInterface"
        "pciDev"
      ];
      boot.kernelModules = [ "vhci-hcd" ];
      chaotic.mesa-git.extraPackages = lib.mkIf config.chaotic.mesa-git.enable [
        (pkgs.runCommand "ferriscope-wsi-layer" { } ''
          install -Dm644 -t $out/share/vulkan/implicit_layer.d \
            ${config.services.moonshine.package}/share/vulkan/implicit_layer.d/VkLayer_FERRISCOPE_wsi.*.json
        '')
      ];
      networking.firewall.interfaces =
        let
          inherit (config.services.moonshine) settings;
        in
        lib.genAttrs [ config.host.lanInterface "tailscale0" ] (_: {
          allowedTCPPorts = [
            (settings.ui.port or 47990)
            (settings.webserver.port_https or 47984)
            (settings.webserver.port or 47989)
            (settings.stream.port or 48010)
          ];
          allowedUDPPorts = [
            5353
            (settings.ui.port or 47990)
            (settings.stream.video.port or 47998)
            (settings.stream.control.port or 47999)
            (settings.stream.audio.port or 48000)
            (settings.stream.audio.microphone_port or 48001)
          ];
        });
      services.moonshine = {
        inherit (config.my) user;
        enable = true;
        logFilter = "moonshine=info,moonshine::tls=error";
        settings =
          let
            heroicExe = lib.getExe pkgs.heroic;
            heroicShutdown = mkShutdown rec {
              match = [
                "-f"
                "/heroic/resources/app\\.asar( |$)"
              ];
              name = "heroic";
              stop = ''pkill -u "$uid" ${lib.escapeShellArgs match} || true'';
            };
            iroriBoxart =
              let
                glyph = pkgs.fetchurl {
                  hash = "sha256-QEKvPcNWvvw56jXFhISReMxrEHbPHZ+8I/sMBspar78=";
                  url = "https://raw.githubusercontent.com/irori-app/irori/9b5dfbac60b6a7af721586997f5b2c7de0e27663/assets/brand/irori-glyph.svg";
                };
              in
              pkgs.runCommand "irori-boxart.png" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
                magick -background '#190f2b' ${glyph} -scale 800% \
                  -gravity center -extent 600x801 $out
              '';
            iroriExe = lib.getExe pkgs.irori;
            iroriShutdown = mkShutdown rec {
              match = [
                "-x"
                "\\.irori-wrapped"
              ];
              name = "irori";
              stop = ''pkill -u "$uid" ${lib.escapeShellArgs match} || true'';
            };
            mkShutdown =
              {
                match,
                name,
                stop,
              }:
              [
                (lib.getExe (
                  pkgs.writeShellApplication {
                    name = "moonshine-${name}-shutdown";
                    runtimeInputs = with pkgs; [
                      coreutils
                      procps
                    ];
                    text = ''
                      uid=$(id -u)
                      running() {
                        pgrep -u "$uid" ${lib.escapeShellArgs match} >/dev/null
                      }

                      running || exit 0

                      ${stop}

                      for _ in {1..30}; do
                        running || exit 0
                        sleep 1
                      done

                      echo "${name} still up after 30s, sending SIGKILL" >&2
                      pkill -KILL -u "$uid" ${lib.escapeShellArgs match} || true

                      for _ in {1..5}; do
                        running || exit 0
                        sleep 1
                      done

                      echo "${name} did not exit" >&2
                      exit 1
                    '';
                  }
                ))
              ];
            steamExe = lib.getExe config.programs.steam.package;
            steamShutdown = mkShutdown {
              match = [
                "-x"
                "steam"
              ];
              name = "steam";
              stop = "${steamExe} -shutdown >/dev/null 2>&1 || true";
            };
          in
          {
            application = [
              {
                boxart = pkgs.fetchurl {
                  hash = "sha256-DRHwibH9TqqqSl/LZd19zfWE0qe1RTjb8uSbPMtAbTQ=";
                  url = "https://cdn2.steamgriddb.com/grid/2b1c6cedeaf9571589e3dc9d51ba20e5.png";
                };
                command = [ heroicExe ];
                pre_command = [ heroicShutdown ];
                title = "Heroic";
              }
              {
                boxart = iroriBoxart;
                command = [
                  iroriExe
                  "--big-picture"
                ];
                pre_command = [ iroriShutdown ];
                title = "Irori";
              }
              {
                command = [
                  steamExe
                  "-steamos3"
                  "steam://open/bigpicture"
                ];
                pre_command = [ steamShutdown ];
                steam_integration = true;
                title = "Steam";
              }
            ];
            application_scanner = [
              {
                command = [
                  steamExe
                  "steam://rungameid/{game_id}"
                ];
                library = "$HOME/.local/share/Steam";
                pre_command = [ steamShutdown ];
                type = "steam";
              }
              {
                command = [
                  heroicExe
                  "--no-gui"
                  "heroic://launch?appName={app_name}&runner={runner}"
                ];
                pre_command = [ heroicShutdown ];
                type = "heroic";
              }
            ];
            compositor.gpu = config.host.pciDev;
            dvr.enabled = true;
            files.transfer = true;
            stream = {
              control.quick_suspend = true;
              video.dynamic_hdr = true;
            };
            usb.enabled = true;
          };
      };
    };
  flake-file.inputs.moonshine = {
    inputs.nixpkgs.follows = "nixpkgs";
    url = "github:hgaiser/moonshine";
  };
}
