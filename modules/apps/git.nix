{ config, ... }:
let
  inherit (config.site.nas) mountRoot;
in
{
  flake.modules.homeManager = {
    profile-base =
      { pkgs, osConfig, ... }:
      {
        programs = {
          delta = {
            enable = true;
            enableGitIntegration = true;
            options = {
              light = false;
              line-numbers = true;
              navigate = true;
              side-by-side = true;
            };
          };
          gh = {
            enable = true;
            settings.aliases = {
              npr = ''
                !case "''${1-}" in
                  "" | -*) pr=$(gh pr list -R NixOS/nixpkgs --author @me --head "$(git branch --show-current)" --json number -q '.[0].number') ;;
                  *) pr=$1; shift ;;
                esac
                [ -n "$pr" ] || { echo "no open PR for this branch" >&2; exit 1; }
                gh workflow run review.yml -R keenanweaver/nixpkgs-review-gha -f pr="$pr" -f x86_64-darwin=no "$@"
              '';
              npr-all = ''!gh npr "$@" -f aarch64-linux=true -f aarch64-darwin=yes_sandbox_relaxed'';
              npr-darwin = ''!gh npr "$@" -f x86_64-linux=false -f aarch64-linux=false -f aarch64-darwin=yes_sandbox_relaxed'';
              npr-linux = ''!gh npr "$@" -f aarch64-linux=true -f aarch64-darwin=no'';
            };
          };
          git = {
            enable = true;
            settings = {
              diff.colorMoved = "default";
              gpg.ssh.allowedSignersFile = "${pkgs.runCommand "git-allowed-signers" { } ''
                awk 'NF { print "${osConfig.my.email}", $0 }' ${osConfig.my.sshKeys} > $out
              ''}";
              merge.conflictstyle = "diff3";
              safe.directory = [
                "${mountRoot}/Projects/Codeberg/nix-config-dendritic"
                "${mountRoot}/Projects/GitHub/keenanweaver.github.io"
                "${mountRoot}/Projects/Gitlab/moka-pics"
              ];
              user = {
                inherit (osConfig.my) email;
                name = osConfig.my.fullName;
              };
            };
          };
        };
      };
    profile-desktop =
      { config, osConfig, ... }:
      {
        programs.git.signing = {
          format = "ssh";
          key = osConfig.sops.secrets."users/${config.home.username}/ssh/id_ed25519".path;
          signByDefault = true;
        };
      };
  };
}
