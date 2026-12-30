{ inputs, config, ... }:
let
  inherit (config.theme)
    accent-lower
    flavor-upper
    mono-font
    mono-size
    sans-font
    ;
in
{
  flake.modules.homeManager.profile-workstation =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    {
      programs.gram = {
        enable = true;
        extensionPackages =
          with inputs.zed-extensions.legacyPackages.${pkgs.stdenv.hostPlatform.system}.zed-extensions; [
            nsis
            powershell
            typos
          ];
        extraPackages = with pkgs; [
          bash-language-server
          lemminx
          nixd
          nixfmt
          powershell
          shellcheck
          shfmt
          taplo
          typos-lsp
          vscode-langservers-extracted
          yaml-language-server
        ];
        settings = {
          autosave = "on_focus_change";
          buffer_font_fallbacks = [ "monospace" ];
          buffer_font_family = mono-font;
          buffer_font_features.calt = true;
          buffer_font_size = 18;
          colorize_brackets = true;
          diagnostics.inline.enabled = true;
          file_scan_exclusions = [
            "**/.direnv"
            "**/.git"
            "**/.hg"
            "**/.jj"
            "**/.svn"
            "**/result"
            "**/result-*"
          ];
          format_on_save = "off";
          git.inline_blame.show_commit_summary = true;
          git_panel.dock = "right";
          granted_extension_capabilities = [
            {
              args = [ "**" ];
              command = "*";
              kind = "process:exec";
            }
          ];
          languages = {
            JSON.prettier.allowed = false;
            JSONC.prettier.allowed = false;
            Markdown.remove_trailing_whitespace_on_save = true;
            NSIS.language_servers = [
              "!nsis-lsp"
              "..."
            ];
            Nix.language_servers = [
              "nixd"
              "!nil"
              "..."
            ];
            TOML.language_servers = [
              "taplo"
              "!tombi"
              "..."
            ];
            XML.prettier.allowed = false;
            YAML.prettier.allowed = false;
          };
          lsp = {
            nixd.settings = config.programs.vscodium.profiles.default.userSettings."nix.serverSettings".nixd;
            powershell-es.binary = {
              arguments = [
                "-HostName gram -HostProfileId 0 -HostVersion 1.0.0 -LogLevel Warning -SessionDetailsPath '${config.xdg.cacheHome}/powershell-editor-services.json' -Stdio"
              ];
              path = lib.getExe pkgs.powershell-editor-services;
            };
            typos.initialization_options.config = "${../../assets/typos.toml}";
          };
          minimap.show = "always";
          outline_panel.dock = "right";
          preview_tabs.enabled = false;
          project_panel.dock = "right";
          restore_on_startup = "last_session";
          show_whitespaces = "selection";
          soft_wrap = "editor_width";
          terminal = {
            font_family = mono-font;
            font_size = mono-size;
            minimum_contrast = 0;
          };
          theme = "Catppuccin ${flavor-upper} (${accent-lower})";
          ui_font_family = sans-font;
          wrap_guides = [
            80
            120
          ];
        };
        tasks = [
          {
            args = [ "$GRAM_FILE" ];
            command = "treefmt";
            hide = "on_success";
            label = "treefmt: current file";
            save = "current";
          }
        ];
      };
      xdg = {
        configFile."gram/themes/catppuccin.json".source =
          "${config.catppuccin.sources.zed}/catppuccin-${accent-lower}.json";
        dataFile."gram/nix-extensions" = {
          onChange = "rm -f ${config.xdg.dataHome}/gram/extensions/index.json";
          text = lib.concatLines (map toString config.programs.gram.extensionPackages);
        };
      };
    };
  flake-file.inputs.zed-extensions = {
    inputs.nixpkgs.follows = "nixpkgs";
    url = "github:SwornSystems/nix-zed-extensions";
  };
}
