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
      tackLook = pkgs.writeShellApplication {
        name = "tack-look";
        runtimeInputs = [
          config.nix.package
          config.systemd.package
          pkgs.coreutils
          pkgs.curl
          pkgs.gnugrep
          pkgs.tack
        ];
        text = ''
          # shellcheck disable=SC2154 # set by systemd's StateDirectory= and RuntimeDirectory=
          state="$STATE_DIRECTORY" runtime="$RUNTIME_DIRECTORY"
          export HOME="$runtime"
          GITHUB_TOKEN="$(systemd-creds cat 'SECRET-GITHUB_TOKEN')"
          export GITHUB_TOKEN
          codeberg_token="$(systemd-creds cat 'SECRET-CODEBERG_TOKEN')"
          ntfy_token="$(systemd-creds cat 'SECRET-NTFY_TOKEN')"

          ${self.lib.mkNtfyNotify {
            token = "$ntfy_token";
            url = "http://127.0.0.1/pins";
          }}

          mkdir -p "$runtime/.tack"
          for f in pins.toml pins.lock.json; do
            curl -fsS --retry 3 --retry-all-errors \
              --header @<(printf 'Authorization: token %s\n' "$codeberg_token") \
              --output "$runtime/.tack/$f" \
              "https://codeberg.org/api/v1/repos/Keenan/nix-config/raw/.tack/$f?ref=dendritic"
          done

          cd "$runtime"
          tack look | grep -v ': unchanged$' >drift || true

          if [ ! -s drift ]; then
            echo "all pins up to date"
            rm -f "$state/last"
            exit 0
          fi
          cat drift
          if cmp -s drift "$state/last"; then
            echo "already notified"
            exit 0
          fi
          cp drift "$state/last"
          ntfy_notify "$(wc -l <drift) tack pins can be updated" "$(cut -d' ' -f1-4 drift)" "pushpin"
        '';
      };
    in
    {
      nix.settings.allowed-users = lib.mkDefault [ "tack-look" ];
      systemd.services.tack-look = {
        description = "Notify when tack pins on dendritic can be updated";
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        serviceConfig = self.lib.systemdSandbox // {
          DynamicUser = true;
          ExecStart = lib.getExe tackLook;
          LoadCredential = [
            "SECRET-CODEBERG_TOKEN:${config.sops.secrets."renovate/codeberg_bot_pat".path}"
            "SECRET-GITHUB_TOKEN:${config.sops.secrets."renovate/github_access_token".path}"
            "SECRET-NTFY_TOKEN:${config.sops.secrets."ntfy/ntfybot_token".path}"
          ];
          RuntimeDirectory = "tack-look";
          StateDirectory = "tack-look";
          Type = "oneshot";
        };
        startAt = "daily";
      };
    };
}
