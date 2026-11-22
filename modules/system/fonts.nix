{ config, ... }:
let
  inherit (config) theme;
  defaultFonts = {
    monospace = [
      theme.mono-font
      "Liberation Mono"
    ];
    sansSerif = [
      theme.sans-font
      "Liberation Sans"
    ];
    serif = [
      theme.serif-font
      "Liberation Serif"
    ];
  };
in
{
  flake.modules = {
    homeManager.profile-desktop = {
      fonts.fontconfig = { inherit defaultFonts; };
      xdg.configFile = {
        "fontconfig/conf.d/10-hm-fonts.conf".force = true;
        # containers don't read the NixOS fontconfig
        "fontconfig/conf.d/20-nixos-system-fonts.conf".text = ''
          <?xml version="1.0"?>
          <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
          <fontconfig>
            <dir>/run/current-system/sw/share/X11/fonts</dir>
          </fontconfig>
        '';
      };
    };
    nixos.profile-desktop =
      { config, pkgs, ... }:
      {
        environment.sessionVariables = {
          # https://www.reddit.com/r/linux_gaming/comments/16lwgnj/comment/k1536zb/?utm_source=reddit&utm_medium=web2x&context=3
          FREETYPE_PROPERTIES = "cff:no-stem-darkening=0 autofitter:no-stem-darkening=0";
          # https://reddit.com/r/kde/comments/1bjgajv/fractional_scaling_still_seems_to_look_worse_than/kvshkoz/?context=3
          QT_SCALE_FACTOR_ROUNDING_POLICY = "RoundPreferFloor";
        };
        fonts = {
          fontDir.enable = true;
          fontconfig = {
            inherit defaultFonts;
            allowBitmaps = false;
            subpixel.rgba = config.host.subpixelLayout;
          };
          packages = with pkgs; [
            geist-font
            inter
            liberation_ttf
            maple-mono.Normal-NF
            material-design-icons
            nerd-fonts.geist-mono
            source-han-sans
            wqy_zenhei
          ];
        };
      };
  };
}
