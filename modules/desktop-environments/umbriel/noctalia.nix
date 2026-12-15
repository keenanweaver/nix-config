{
  self,
  inputs,
  config,
  ...
}:
let
  inherit (config) site theme;
in
{
  caches.noctalia = {
    key = "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=";
    url = "https://noctalia.cachix.org";
  };
  flake.modules = {
    homeManager.noctalia =
      { lib, config, ... }:
      let
        accent = hex.${theme.accent-lower};
        ansi =
          shade: lib.mapAttrs (_: c: c.${shade}.hex) (lib.filterAttrs (_: lib.isAttrs) palette.ansiColors);
        hex = lib.mapAttrs (_: c: c.hex) palette.colors;
        palette =
          (lib.importJSON "${config.catppuccin.sources.palette}/palette.json").${theme.flavor-lower};
        paletteName = "catppuccin-${theme.flavor-lower}-${theme.accent-lower}";
      in
      {
        imports = [
          inputs.noctalia.homeModules.default
        ];
        programs.noctalia = {
          enable = true;
          customPalettes.${paletteName} = {
            version = 2;
            base = "Catppuccin";
            dark = {
              error = hex.red;
              hover = hex.surface2;
              on_error = hex.crust;
              on_hover = hex.text;
              on_primary = hex.crust;
              on_secondary = hex.crust;
              on_surface = hex.text;
              on_surface_variant = hex.subtext0;
              on_tertiary = hex.crust;
              outline_variant = hex.surface1;
              primary = accent;
              secondary = hex.peach;
              surface = hex.base;
              surface_container = hex.surface0;
              terminal = {
                background = hex.base;
                bright = ansi "bright";
                cursor = hex.rosewater;
                cursor_text = hex.crust;
                foreground = hex.text;
                normal = ansi "normal";
                selection_bg = hex.surface2;
                selection_fg = hex.text;
              };
              tertiary = hex.teal;
            };
          };
          settings = {
            bar.main = {
              center = [ "clock" ];
              end = [
                "tray"
                "network"
                "bluetooth"
                "volume"
                "brightness"
                "nightlight"
                "battery"
                "control-center"
                "session"
              ];
              margin_ends = 0;
              position = "top";
              start = [
                "launcher"
                "workspaces"
              ];
            };
            calendar.enabled = true;
            control_center.calendar.show_week_numbers = true;
            dock.enabled = false;
            idle = {
              behavior = {
                lock = {
                  action = "lock";
                  enabled = true;
                  timeout = 300;
                };
                screen-off = {
                  action = "screen_off";
                  enabled = true;
                  timeout = 330;
                };
                suspend = {
                  action = "lock_and_suspend";
                  enabled = true;
                  timeout = 600;
                };
              };
              behavior_order = [
                "lock"
                "screen-off"
                "suspend"
              ];
            };
            location = site.location // {
              auto_locate = false;
            };
            nightlight = {
              enabled = true;
              temperature_day = 6500;
              temperature_night = 3300;
            };
            notification.enable_daemon = true;
            shell = {
              polkit_agent = true;
              umbriel_overview_type_to_launch_enabled = true;
            };
            theme = {
              custom_palette = paletteName;
              mode = "dark";
              source = "custom";
            };
            wallpaper = {
              default.path = theme.wallpaper;
              enabled = true;
              fill_mode = "crop";
            };
            weather = {
              enabled = true;
              unit = "imperial";
            };
          };
        };
      };
    nixos.noctalia =
      { ... }:
      {
        imports = [
          inputs.noctalia.nixosModules.default
        ];
        home-manager.sharedModules = [ self.modules.homeManager.noctalia ];
        nix.settings = self.lib.mkCacheSettings [ config.caches.noctalia ];
        programs.noctalia = {
          enable = true;
          recommendedServices.enable = true;
        };
      };
  };
  flake-file.inputs.noctalia.url = "github:noctalia-dev/noctalia/cachix";
}
