{
  flake.modules.homeManager.profile-desktop =
    {
      lib,
      config,
      pkgs,
      osConfig,
      ...
    }:
    let
      containerEnv = ''
        if [ -n "''${CONTAINER_ID:-}" ] && [ -z "''${__DBX_NIX_ENV_SOURCED:-}" ]; then
          export __DBX_NIX_ENV_SOURCED=1 ZSH_DISABLE_COMPFIX=true
          unset GDK_PIXBUF_MODULE_FILE GIO_EXTRA_MODULES GTK_PATH LD_LIBRARY_PATH QML2_IMPORT_PATH QT_PLUGIN_PATH
          export XDG_DATA_DIRS="/usr/local/share:/usr/share''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}"
          export PATH="$PATH:$HOME/.local/bin:${config.home.profileDirectory}/bin:/run/current-system/sw/bin"
        fi
      '';
    in
    lib.mkMerge [
      { programs.distrobox.enable = lib.mkDefault osConfig.virtualisation.podman.enable; }
      (lib.mkIf config.programs.distrobox.enable {
        home = {
          activation.distroboxDesktopEntries = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            { grep -lsE '/nix/store/[a-z0-9]{32}-distrobox-' ${config.xdg.dataHome}/applications/*.desktop || :; } | while read -r f; do
              run sed -i -E 's|/nix/store/[a-z0-9]{32}-distrobox-[^/]+/bin/|${config.home.profileDirectory}/bin/|g' "$f"
            done
          '';
          packages = with pkgs; [
            distrobox-tui
            kontainer
          ];
          shellAliases = {
            db = "distrobox";
            dbe = "db enter";
          };
        };
        programs = {
          bash.bashrcExtra = containerEnv;
          distrobox.settings = {
            DBX_CONTAINER_CLEAN_PATH = "1";
            container_additional_volumes = "/nix/store:/nix/store:ro";
            container_init_hook = lib.concatStringsSep "; " (
              [ "mkdir -p /etc/profiles" ]
              ++ map (p: "ln -sfnT /run/host${p} ${p} || :") [
                "/etc/static"
                "/etc/profiles/per-user"
                "/run/current-system"
              ]
            );
          };
          zsh.envExtra = containerEnv;
        };
      })
    ];
}
