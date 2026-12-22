{ inputs, config, ... }:
let
  inherit (config.theme) mono-font mono-size;
in
{
  flake.modules = {
    homeManager.profile-workstation =
      {
        lib,
        config,
        pkgs,
        osConfig,
        ...
      }:
      {
        programs.vscodium = {
          enable = true;
          profiles.default = {
            enableExtensionUpdateCheck = false;
            enableMcpIntegration = true;
            enableUpdateCheck = false;
            extensions =
              (with pkgs.vscode-marketplace; [
                anthropic.claude-code
                ban.spellright
                christian-kohler.path-intellisense
                eamodio.gitlens
                formulahendry.code-runner
                foxundermoon.shell-format
                ibecker.treefmt-vscode
                idleberg.nsis
                jnoortheen.nix-ide
                mads-hartmann.bash-ide-vscode
                mkhl.direnv
                ms-vscode.powershell
                redhat.vscode-xml
                redhat.vscode-yaml
                tamasfe.even-better-toml
                tekumara.typos-vscode
                timonwong.shellcheck
                usernamehw.errorlens
                yzhang.markdown-all-in-one
              ])
              ++ (with pkgs.vscode-extensions; [
                editorconfig.editorconfig
              ]);
            userSettings =
              let
                flake = ''(builtins.getFlake "${config.programs.nh.flake}")'';
                nixExcludes = lib.genAttrs [
                  "**/.direnv/**"
                  "**/result-*/**"
                  "**/result/**"
                ] (_: true);
              in
              {
                "[nix]"."editor.defaultFormatter" = "jnoortheen.nix-ide";
                "bashIde.shellcheckPath" = "";
                "chat.disableAIFeatures" = true;
                "claudeCode.preferredLocation" = "panel";
                "diffEditor.ignoreTrimWhitespace" = false;
                "direnv.restart.automatic" = true;
                "editor.bracketPairColorization.enabled" = true;
                "editor.cursorBlinking" = "smooth";
                "editor.fontFamily" = "'${mono-font}', 'monospace', monospace";
                "editor.fontLigatures" = true;
                "editor.fontSize" = 18;
                "editor.formatOnSave" = false;
                "editor.guides.bracketPairs" = "active";
                "editor.linkedEditing" = true;
                "editor.minimap.renderCharacters" = false;
                "editor.renderControlCharacters" = true;
                "editor.rulers" = [
                  80
                  120
                ];
                "editor.semanticHighlighting.enabled" = true;
                "editor.tabCompletion" = "on";
                "editor.wordWrap" = "on";
                "files.autoSave" = "onFocusChange";
                "files.insertFinalNewline" = true;
                "files.trimFinalNewlines" = true;
                "files.trimTrailingWhitespace" = true;
                "files.watcherExclude" = nixExcludes;
                "git.allowForcePush" = true;
                "git.autofetch" = true;
                "git.closeDiffOnOperation" = true;
                "git.confirmSync" = false;
                "git.enableCommitSigning" = true;
                "gitlens.telemetry.enabled" = false;
                "nix.enableLanguageServer" = true;
                "nix.serverPath" = lib.getExe pkgs.nixd;
                "nix.serverSettings".nixd = {
                  formatting.command = [ (lib.getExe pkgs.nixfmt) ];
                  nixpkgs.expr = "import (import \"${config.programs.nh.flake}/.tack\" { }).nixpkgs { }";
                  options = {
                    home-manager.expr = "${flake}.nixosConfigurations.${osConfig.networking.hostName}.options.home-manager.users.type.getSubOptions []";
                    nixos.expr = "${flake}.nixosConfigurations.${osConfig.networking.hostName}.options";
                  };
                };
                "powershell.integratedConsole.focusConsoleOnExecute" = false;
                "powershell.integratedConsole.showOnStartup" = false;
                "powershell.powerShellAdditionalExePaths".exePath = lib.getExe pkgs.powershell;
                "redhat.telemetry.enabled" = false;
                "search.exclude" = nixExcludes;
                "security.workspace.trust.enabled" = false;
                "telemetry.telemetryLevel" = "off";
                "terminal.integrated.fontFamily" = mono-font;
                "terminal.integrated.fontSize" = mono-size;
                "terminal.integrated.fontWeight" = "normal";
                "terminal.integrated.minimumContrastRatio" = 1;
                "terminal.integrated.scrollback" = 10000;
                "typos.config" = "${../../assets/typos.toml}";
                "update.mode" = "none";
                "window.menuBarVisibility" = "toggle";
                "window.titleBarStyle" = "custom";
                "workbench.editor.enablePreview" = false;
                "workbench.editorAssociations".git-rebase-todo = "gitlens.rebase";
                "workbench.sideBar.location" = "right";
                "workbench.startupEditor" = "none";
              };
          };
        };
      };
    nixos.profile-workstation.nixpkgs.overlays = [ inputs.nix-vscode-extensions.overlays.default ];
  };
  flake-file.inputs.nix-vscode-extensions = {
    inputs.nixpkgs.follows = "nixpkgs";
    url = "github:nix-community/nix-vscode-extensions";
  };
}
