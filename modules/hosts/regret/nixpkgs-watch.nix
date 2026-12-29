{ self, ... }:
{
  configurations.nixos.regret.module =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    let
      nixpkgsWatch = pkgs.writeShellApplication {
        name = "nixpkgs-watch";
        runtimeInputs = [
          config.systemd.package
          pkgs.curl
        ];
        text = ''
          # shellcheck disable=SC2154 # set by systemd's StateDirectory=
          state_file="$STATE_DIRECTORY/last-release"
          ntfy_token="$(systemd-creds cat 'SECRET-NTFY_TOKEN')"

          ${self.lib.mkNtfyNotify {
            token = "$ntfy_token";
            url = "http://127.0.0.1/pins";
          }}

          release=$(curl -fsS --retry 3 --retry-all-errors -o /dev/null -w '%{redirect_url}' \
            https://channels.nixos.org/nixos-unstable)
          release="''${release##*/}"
          if [ -z "$release" ]; then
            echo "failed to resolve nixos-unstable" >&2
            exit 1
          fi

          last=$(cat "$state_file" 2>/dev/null || true)
          if [ "$release" = "$last" ]; then
            echo "nixos-unstable unchanged ($release)"
            exit 0
          fi
          echo "$release" >"$state_file"
          if [ -z "$last" ]; then
            echo "no prior state; recording $release without notifying"
            exit 0
          fi

          echo "nixos-unstable moved: $last -> $release"
          ntfy_notify "nixpkgs moved" "''${last%.*} -> ''${release%.*}
          https://github.com/NixOS/nixpkgs/compare/''${last##*.}...''${release##*.}" "package"
        '';
      };
    in
    {
      sops.secrets."ntfy/ntfybot_token" = { };
      systemd.services.nixpkgs-watch = {
        description = "Notify when nixos-unstable advances";
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        serviceConfig = self.lib.systemdSandbox // {
          DynamicUser = true;
          ExecStart = lib.getExe nixpkgsWatch;
          LoadCredential = [ "SECRET-NTFY_TOKEN:${config.sops.secrets."ntfy/ntfybot_token".path}" ];
          StateDirectory = "nixpkgs-watch";
          Type = "oneshot";
        };
        startAt = "hourly";
      };
    };
}
