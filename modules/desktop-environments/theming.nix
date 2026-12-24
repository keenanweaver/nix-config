{
  self,
  inputs,
  lib,
  config,
  ...
}:
let
  inherit (config.theme)
    GTK-THEME
    accent-lower
    accent-upper
    cursor-theme
    flavor-accent
    flavor-lower
    flavor-upper
    icon-theme
    mono-font
    mono-size
    sans-font
    wallpaper
    wallpaper-secondary
    ;
  catppuccinCommon = {
    enable = true;
    accent = accent-lower;
    autoEnable = true;
  };
in
{
  flake.modules = {
    homeManager = {
      catppuccin =
        {
          lib,
          config,
          pkgs,
          osConfig,
          ...
        }:
        let
          inherit (config.catppuccin) sources;
          palette = (lib.importJSON "${sources.palette}/palette.json").${flavor-lower}.colors;
          resolveVar =
            v:
            let
              m = builtins.match "var\\(--([a-z0-9-]+)\\)" v;
            in
            if m == null then v else resolveVar rewaitaVars.${lib.head m};
          rewaitaColors = lib.mapAttrs (_: resolveVar) rewaitaVars // {
            accent-color = palette.${accent-lower}.hex;
            accent-fg-color = resolveVar rewaitaVars.window-bg-color;
            border-color = "transparent";
            dark-1 = palette.surface0.hex;
            dark-5 = palette.crust.hex;
          };
          rewaitaTheme = lib.readFile "${inputs.rewaita-color-palettes}/dark/Catppuccin ${flavor-upper}.css";
          rewaitaThemes = "${inputs.rewaita}/src/themes";
          rewaitaVars = lib.listToAttrs (
            lib.concatMap (
              line:
              let
                m = builtins.match " *--([a-z0-9-]+): *([^;]+);.*" line;
              in
              lib.optional (m != null) (lib.nameValuePair (lib.elemAt m 0) (lib.elemAt m 1))
            ) (lib.splitString "\n" rewaitaTheme)
          );
        in
        {
          imports = [ inputs.catppuccin.homeModules.catppuccin ];
          catppuccin = catppuccinCommon // {
            cursors = {
              enable = true;
              accent = accent-lower;
            };
            mangohud.enable = false;
            micro.transparent = true;
            nvim.enable = false;
            vscodium.profiles.default.accent = accent-lower;
            yazi.enable = false;
          };
          dconf.settings = {
            "org/gnome/desktop/interface".color-scheme = "prefer-dark";
            "org/gnome/desktop/wm/preferences".button-layout = "icon:minimize,maximize,close";
          };
          gtk = {
            enable = true;
            cursorTheme = {
              name = cursor-theme;
              size = 24;
            };
            font = {
              package = pkgs.geist-font;
              name = sans-font;
              size = 12;
            };
            gtk2.force = true;
            gtk3.extraConfig = {
              gtk-application-prefer-dark-theme = true;
              gtk-button-images = true;
              gtk-decoration-layout = "icon:minimize,maximize,close";
              gtk-enable-animations = true;
              gtk-menu-images = true;
              gtk-modules = "colorreload-gtk-module";
              gtk-primary-button-warps-slider = true;
              gtk-sound-theme-name = "ocean";
              gtk-toolbar-style = "3";
              gtk-xft-antialias = 1;
              gtk-xft-hinting = 1;
              gtk-xft-hintstyle = "hint${osConfig.fonts.fontconfig.hinting.style}";
              gtk-xft-rgba = osConfig.fonts.fontconfig.subpixel.rgba;
            };
            gtk4.extraConfig = {
              gtk-decoration-layout = "icon:minimize,maximize,close";
              gtk-enable-animations = true;
              gtk-font-rendering = "manual";
              gtk-primary-button-warps-slider = true;
              gtk-sound-theme-name = "ocean";
              gtk-theme-name = "Catppuccin-GTK-${accent-upper}-Dark";
              gtk-xft-antialias = 1;
              gtk-xft-hinting = 1;
              gtk-xft-hintstyle = "hint${osConfig.fonts.fontconfig.hinting.style}";
              gtk-xft-rgba = osConfig.fonts.fontconfig.subpixel.rgba;
            };
            theme.name = "Adwaita";
          };
          home = {
            file.".var/app/com.obsproject.Studio/config/obs-studio/themes" = {
              recursive = true;
              source = "${inputs.catppuccin-obs}/themes";
            };
            packages = with pkgs; [
              (magnetic-catppuccin-gtk.override {
                accent = [ accent-lower ];
                shade = "dark";
              })
              ## GNOME
              adwaita-icon-theme
              gnome-settings-daemon
              gsettings-desktop-schemas
              gsettings-qt
              hicolor-icon-theme
            ];
            pointerCursor.enable = true;
            sessionVariables = {
              GTK_THEME = "Catppuccin-GTK-Lavender-Dark";
              GTK_USE_PORTAL = "1";
              LS_COLORS = "$(${lib.getExe pkgs.vivid} generate catppuccin-${flavor-lower})";
              XCURSOR_NAME = cursor-theme;
              XCURSOR_SIZE = "24";
            };
          };
          programs = {
            bat.config.pager = "less -FR";
            btop.settings.theme_background = false;
            freetube.settings.baseTheme = "catppuccin${flavor-upper}";
            halloy.settings.font = {
              family = mono-font;
              size = 20;
            };
            lazygit.settings.gui = {
              border = "single";
              mainPanelSplitMode = "vertical";
              nerdFontsVersion = "3";
              scrollHeight = 10;
              scrollOffMargin = 4;
              showFileTree = false;
              sidePanelWidth = 0.3333;
            };
          };
          xdg = {
            configFile = {
              Kvantum = {
                recursive = true;
                source = ../../assets/theming/Kvantum;
              };
              "gtk-3.0/gtk.css".text = lib.replaceStrings (map (n: "@${n}") (
                lib.attrNames rewaitaColors
              )) (lib.attrValues rewaitaColors) (lib.readFile "${rewaitaThemes}/gtk3-template/gtk.css");
              "gtk-4.0/gtk.css".text = ''
                ${rewaitaTheme}
                @define-color accent_bg_color ${rewaitaColors.accent-color};
                @define-color accent_fg_color ${rewaitaColors.accent-fg-color};
              '';
              "powershell/Microsoft.PowerShell_profile.ps1".text = ''
                Import-Module Catppuccin
                $Flavor = $Catppuccin['${flavor-upper}']
              '';
              "yazi/Catppuccin-${flavor-lower}.tmTheme".source =
                "${sources.bat}/Catppuccin ${flavor-upper}.tmTheme";
              "yazi/theme.toml".text =
                lib.replaceStrings [ ''overall = { bg = "#1e1e2e" }'' ] [ ''overall = { bg = "reset" }'' ]
                  (builtins.readFile "${sources.yazi}/${flavor-lower}/catppuccin-${flavor-accent}.toml");
            };
            dataFile = {
              # Flatpak theming issue workarounds
              "fonts/inter".source = "${pkgs.inter}/share/fonts/opentype";
              "krita/color-schemes/Catppuccin${flavor-upper}${accent-upper}.colors".source = "${
                pkgs.catppuccin-kde.override {
                  accents = [ accent-lower ];
                  flavour = [ flavor-lower ];
                }
              }/share/color-schemes/Catppuccin${flavor-upper}${accent-upper}.colors";
              "powershell/Modules/Catppuccin".source = inputs.catppuccin-powershell;
              "themes/${GTK-THEME}".source = "${pkgs.kdePackages.breeze-gtk}/share/themes/${GTK-THEME}";
            };
          };
        };
      plasma-manager =
        {
          lib,
          osConfig,
          ...
        }:
        {
          programs = {
            kate.editor.font = {
              family = mono-font;
              pointSize = mono-size;
            };
            konsole.profiles = {
              "${osConfig.my.user}" = {
                colorScheme = "catppuccin-${flavor-lower}-transparent";
                font = {
                  name = mono-font;
                  size = mono-size;
                };
              };
            };
            plasma = {
              configFile.kdeglobals = {
                General = {
                  XftHintStyle = "hint${osConfig.fonts.fontconfig.hinting.style}";
                  XftSubPixel = osConfig.fonts.fontconfig.subpixel.rgba;
                };
                KDE.widgetStyle = "Darkly";
              };
              fonts = {
                fixedWidth = {
                  family = mono-font;
                  pointSize = mono-size;
                };
                general = {
                  family = sans-font;
                  pointSize = 12;
                };
                menu = {
                  family = sans-font;
                  pointSize = 12;
                };
                small = {
                  family = sans-font;
                  pointSize = 12;
                };
                toolbar = {
                  family = sans-font;
                  pointSize = 12;
                };
                windowTitle = {
                  family = sans-font;
                  pointSize = 12;
                };
              };
              kscreenlocker.appearance.wallpaper = "${wallpaper}";
              workspace = {
                # Global theme
                # plasma-apply-lookandfeel --list
                # Colors
                # plasma-apply-colorscheme --list-schemes
                colorScheme = "Catppuccin${flavor-upper}${accent-upper}";
                # Cursors
                # plasma-apply-cursortheme --list-themes
                cursor = {
                  size = 24;
                  theme = cursor-theme;
                };
                # Icons
                iconTheme = icon-theme;
                # System sounds
                soundTheme = "ocean";
                # Splash Screen
                splashScreen.theme = lib.mkDefault "Catppuccin-${flavor-upper}-${accent-upper}";
                # Plasma Style
                # plasma-apply-desktoptheme --list-themes
                theme = "Utterly-Round";
                # Wallpaper
                wallpaper = [
                  wallpaper
                  wallpaper-secondary
                ];
                # Window decorations
                windowDecorations = {
                  library = "org.kde.klassy";
                  theme = "Klassy";
                };
              };
            };
          };
          xdg = {
            configFile = {
              darklyrc.text = ''
                [Common]
                OutlineCloseButton=true
                ShadowSize=ShadowMedium

                [Style]
                DolphinSidebarOpacity=80
                MenuItemDrawStrongFocus=false
                MenuOpacity=70
                TabDrawHighlight=true
                TabUseBrighterCloseIcon=true
                ToolBarOpacity=80
                UnifiedTabBarKonsole=true
                renderThinSeperatorBetweenTheScrollBar=true

                [Windeco]
                DrawBackgroundGradient=true
                TitleAlignment=AlignCenter
              '';
              "klassy/klassyrc".text = ''
                [Global]
                LookAndFeelSet=Catppuccin-${flavor-upper}-${accent-upper}

                [Style]
                MenuOpacity=70

                [Windeco]
                AnimationsSpeedRelativeSystem=8

                [SystemIconGeneration]
                KlassyDarkIconThemeInherits=Papirus-Dark
                KlassyIconThemeInherits=Papirus
              '';
            };
            dataFile = {
              "konsole/catppuccin-${flavor-lower}-transparent.colorscheme".source =
                ../../assets/theming/catppuccin-${flavor-lower}-transparent.colorscheme;
              "konsole/catppuccin-${flavor-lower}.colorscheme".source =
                "${inputs.catppuccin-konsole}/themes/catppuccin-${flavor-lower}.colorscheme";
            };
          };
        };
      profile-desktop.programs.lazyvim.plugins.colorscheme = ''
        return {
          {
            "catppuccin/nvim",
            name = "catppuccin",
            lazy = true,
            opts = {
              flavour = "${flavor-lower}",
              transparent_background = true,
              float = {
                transparent = true,
              },
              custom_highlights = function(colors)
                local accent = colors.${accent-lower}
                return {
                  BlinkCmpMenuBorder = { fg = accent },
                  FloatBorder = { fg = accent },
                  NoiceConfirmBorder = { fg = accent },
                  PmenuBorder = { fg = accent },
                  SnacksDashboardDesc = { fg = accent },
                  SnacksDashboardHeader = { fg = accent },
                  SnacksPickerMatch = { fg = accent },
                  Title = { fg = accent, style = { "bold" } },
                  WhichKeyGroup = { fg = accent },
                }
              end,
              integrations = {
                lualine = {
                  all = function(colors)
                    local accent = colors.${accent-lower}
                    return {
                      normal = {
                        a = { bg = accent },
                        b = { fg = accent },
                      },
                      inactive = {
                        a = { fg = accent },
                      },
                    }
                  end,
                },
              },
            },
          },
          {
            "LazyVim/LazyVim",
            opts = {
              colorscheme = "catppuccin-${flavor-lower}",
            },
          },
        }
      '';
      profile-gaming = {
        home.file."Games/Heroic/catppuccin-${flavor-accent}.css".source =
          "${inputs.catppuccin-heroic}/themes/catppuccin-${flavor-accent}.css";
        services.flatpak.overrides."com.fightcade.Fightcade".Environment.GTK_THEME = GTK-THEME;
      };
    };
    nixos = {
      catppuccin =
        { ... }:
        {
          imports = [ inputs.catppuccin.nixosModules.catppuccin ];
          boot.kernelParams = [ "fbcon=font:TER16x32" ];
          catppuccin = catppuccinCommon // {
            plymouth.enable = false;
          };
          home-manager.sharedModules = [ self.modules.homeManager.catppuccin ];
          nix.settings = {
            extra-substituters = [
              "https://catppuccin.cachix.org"
            ];
            extra-trusted-public-keys = [
              "catppuccin.cachix.org-1:noG/4HkbhJb+lUAdKrph6LaozJvAeEEZj4N732IysmU="
            ];
          };
          programs.dconf.enable = true;
        };
      kde =
        { pkgs, ... }:
        {
          environment.systemPackages = with pkgs; [
            (catppuccin-kde.override {
              accents = [ accent-lower ];
              flavour = [ flavor-lower ];
            })
            (catppuccin-papirus-folders.override {
              accent = accent-lower;
              flavor = flavor-lower;
            })
            darkly
            klassy
            plasma-panel-colorizer
            utterly-round-plasma-style
          ];
        };
    };
  };
  theme =
    let
      accent-lower = "lavender";
      flavor-accent = "${flavor-lower}-${accent-lower}";
      flavor-lower = "mocha";
    in
    {
      inherit accent-lower flavor-accent flavor-lower;
      GTK-THEME = "Breeze-Dark";
      accent-upper = lib.toSentenceCase accent-lower;
      cursor-theme = "catppuccin-${flavor-accent}-cursors";
      flavor-upper = lib.toSentenceCase flavor-lower;
      icon-theme = "Papirus-Dark";
      mono-font = "GeistMono Nerd Font";
      mono-size = 14;
      sans-font = "Geist";
      serif-font = "Geist Serif";
      wallpaper = "${../../assets/theming/wallpapers/puffy-stars.jpg}";
      wallpaper-secondary = "${../../assets/theming/wallpapers/dark-waves.jpg}";
    };
  flake-file.inputs = {
    catppuccin = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:catppuccin/nix";
    };
    catppuccin-heroic = {
      flake = false;
      url = "github:catppuccin/heroic";
    };
    catppuccin-konsole = {
      flake = false;
      url = "github:catppuccin/konsole";
    };
    catppuccin-obs = {
      flake = false;
      url = "github:catppuccin/obs";
    };
    catppuccin-powershell = {
      flake = false;
      url = "github:catppuccin/powershell";
    };
    rewaita = {
      flake = false;
      url = "github:SwordPuffin/Rewaita";
    };
    rewaita-color-palettes = {
      flake = false;
      url = "github:SwordPuffin/Rewaita-Color-Palettes";
    };
  };
}
