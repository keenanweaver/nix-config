{ lib, config, ... }:
let
  inherit (config.site) nas;
in
{
  flake.modules.homeManager.profile-base =
    { pkgs, ... }:
    {
      programs.nh = {
        enable = true;
        clean = {
          enable = true;
          extraArgs = "--keep-since 14d --keep 3 --optimise";
        };
        flake = "${nas.mountRoot}/Projects/Codeberg/nix-config-dendritic";
      };
      systemd.user.services.nh-clean.Service.ExecStartPre =
        "-${lib.getExe' pkgs.coreutils "rm"} -rf %h/.cache/nix/tarball-cache-v2";
    };
}
