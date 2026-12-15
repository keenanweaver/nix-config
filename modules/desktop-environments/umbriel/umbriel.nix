{
  self,
  inputs,
  config,
  ...
}:
let
  inherit (config.theme) accent-lower flavor-lower;
in
{
  flake.modules = {
    homeManager.umbriel =
      { lib, config, ... }:
      let
        accent = hex.${accent-lower};
        hex = lib.mapAttrs (
          _: c: c.hex
        ) (lib.importJSON "${config.catppuccin.sources.palette}/palette.json").${flavor-lower}.colors;
      in
      {
        imports = [ inputs.umbriel.homeModules.default ];
        programs.umbriel = {
          enable = true;
          settings = {
            appearance = {
              border_width = 1;
              corner_radius = 20;
              prefer_no_csd = true;
            };
            colors = {
              accent_primary = accent;
              accent_secondary = hex.peach;
              backdrop = hex.crust;
              background = hex.base;
              border = {
                focused = accent;
                outer = hex.crust;
                unfocused = hex.surface2;
              };
              error = hex.red;
              insert_hint = "${accent}80";
              overview = {
                background_tint = "${hex.crust}80";
                badge = accent;
                workspace_background = "${hex.mantle}80";
              };
              tab_bar = {
                active = accent;
                active_text = hex.crust;
                active_unfocused = hex.surface1;
                active_unfocused_text = hex.text;
                background = hex.mantle;
                text = hex.subtext0;
                urgent = hex.red;
                urgent_text = hex.crust;
              };
              text_muted = hex.subtext0;
              text_primary = hex.text;
              title_bar = {
                inherit (hex) text;
                background = hex.surface0;
                background_unfocused = hex.mantle;
                close = hex.red;
                close_glyph = hex.crust;
                close_glyph_hover = hex.crust;
                maximize = accent;
                maximize_glyph = hex.crust;
                maximize_glyph_hover = hex.crust;
                minimize = hex.yellow;
                minimize_glyph = hex.crust;
                minimize_glyph_hover = hex.crust;
                text_unfocused = hex.subtext0;
              };
              warning = hex.yellow;
            };
            # Qt only loads the Plasma theme and menus by itself when the desktop is KDE
            environment = {
              QT_QPA_PLATFORMTHEME = "kde";
              XDG_MENU_PREFIX = "plasma-";
            };
            general.autostart = [ "noctalia" ];
            input = {
              keyboard = {
                layout = "us";
                numlock_toggle = false;
                repeat_delay = 250;
                repeat_rate = 25;
              };
              mouse.accel_profile = "flat";
              touchpad = {
                natural_scroll = true;
                tap = true;
              };
            };
            keybinds =
              let
                locked = action: {
                  inherit action;
                  allow_when_locked = true;
                };
                once = action: {
                  inherit action;
                  repeat = false;
                };
              in
              {
                "Alt+F2" = once "spawn noctalia msg panel-toggle launcher";
                "Alt+Shift+F4" = once "window-close";
                "Alt+Shift+Tab" = "spawn noctalia msg window-switcher hold reverse";
                "Alt+Tab" = "spawn noctalia msg window-switcher hold";
                "Mod+1" = "workspace-switch --index 1";
                "Mod+2" = "workspace-switch --index 2";
                "Mod+3" = "workspace-switch --index 3";
                "Mod+C" = "column-center";
                "Mod+Comma" = once "spawn noctalia msg settings-toggle";
                "Mod+Down" = "window-focus-down";
                "Mod+F" = once "window-toggle-maximize";
                "Mod+F1" = once "cheatsheet-toggle";
                "Mod+F12" = once "spawn wezterm";
                "Mod+L" = once "spawn noctalia msg session lock";
                "Mod+Left" = "window-focus-left";
                "Mod+O" = once "overview-toggle";
                "Mod+Print" = once "spawn noctalia msg screenshot-window";
                "Mod+Q" = once "window-close";
                "Mod+R" = "window-cycle-primary-extent";
                "Mod+Return" = once "spawn wezterm";
                "Mod+Right" = "window-focus-right";
                "Mod+S" = once "spawn noctalia msg panel-toggle control-center";
                "Mod+Shift+1" = "column-move-to-workspace --index 1";
                "Mod+Shift+2" = "column-move-to-workspace --index 2";
                "Mod+Shift+3" = "column-move-to-workspace --index 3";
                "Mod+Shift+Down" = "window-move-down";
                "Mod+Shift+E" = once "session-quit skip-confirmation";
                "Mod+Shift+Escape" = once "shortcuts-inhibit-toggle" // {
                  allow_when_inhibited = true;
                };
                "Mod+Shift+F" = once "window-toggle-fullscreen";
                "Mod+Shift+Left" = "column-move-left";
                "Mod+Shift+N" = once "spawn noctalia msg nightlight-toggle";
                "Mod+Shift+O" = once "overview-toggle spread";
                "Mod+Shift+Right" = "column-move-right";
                "Mod+Shift+S" = once "spawn noctalia msg screenshot-region";
                "Mod+Shift+Up" = "window-move-up";
                "Mod+Shift+V" = once "spawn noctalia msg panel-toggle clipboard";
                "Mod+Shift+WheelDown" = "column-move-right";
                "Mod+Shift+WheelUp" = "column-move-left";
                "Mod+Space" = once "spawn noctalia msg panel-toggle launcher";
                "Mod+Up" = "window-focus-up";
                "Mod+V" = once "window-toggle-floating";
                "Mod+W" = once "column-toggle-tabbed";
                "Mod+WheelDown" = "window-focus-right";
                "Mod+WheelUp" = "window-focus-left";
                Print = once "spawn noctalia msg screenshot-fullscreen";
                XF86AudioLowerVolume = locked "spawn noctalia msg volume-down";
                XF86AudioMute = locked "spawn noctalia msg volume-mute" // {
                  repeat = false;
                };
                XF86AudioNext = locked "spawn noctalia msg media next";
                XF86AudioPlay = locked "spawn noctalia msg media toggle" // {
                  repeat = false;
                };
                XF86AudioPrev = locked "spawn noctalia msg media previous";
                XF86AudioRaiseVolume = locked "spawn noctalia msg volume-up";
                XF86MonBrightnessDown = locked "spawn noctalia msg brightness-down";
                XF86MonBrightnessUp = locked "spawn noctalia msg brightness-up";
              };
            layer_rule = [
              {
                blur = true;
                blur_ignore_alpha = 0.6;
                blur_optimized = false;
                match.namespace = ''^noctalia-(bar-[^"]+|notification|dock|panel|attached-panel|osd)$'';
              }
            ];
            layout = {
              gap = 12;
              scrolling = {
                center_focused = "on_overflow";
                default_extent_fraction = 0.5;
              };
            };
            window_rule = [
              { blur = true; }
              {
                default_floating = true;
                default_floating_size_px = {
                  height = 920;
                  width = 1080;
                };
                match.app_id = "^dev\\.noctalia\\.Noctalia$";
              }
              {
                default_floating = true;
                default_floating_size_px = {
                  height = 600;
                  width = 800;
                };
                match.app_id = "^dev\\.noctalia\\.UmbrielSharePicker$";
              }
              {
                default_floating = true;
                default_focused = false;
                default_pinned = true;
                focus_on_activate = false;
                match.title = "^(Picture-in-Picture|Picture in picture)$";
              }
            ];
          };
        };
      };
    nixos = {
      profile-umbriel.imports = with self.modules.nixos; [
        noctalia
        umbriel
      ];
      umbriel = {
        imports = [ inputs.umbriel.nixosModules.default ];
        home-manager.sharedModules = [ self.modules.homeManager.umbriel ];
        programs.umbriel.enable = true;
      };
    };
  };
  flake-file.inputs.umbriel.url = "github:noctalia-dev/umbriel/cachix";
}
