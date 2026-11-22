{ inputs, ... }:
{
  flake.modules.homeManager.profile-desktop =
    {
      lib,
      pkgs,
      ...
    }:
    {
      imports = [
        inputs.lazyvim-nix.homeManagerModules.default
      ];
      home.sessionVariables.EDITOR = lib.mkDefault "nvim";
      programs.lazyvim = {
        enable = true;
        config.options = ''
          vim.g.lazyvim_python_lsp = "basedpyright"
        '';
        extraPackages = with pkgs; [
          basedpyright
          bash-language-server
          clang
          clang-tools
          cmake-lint
          docker-compose-language-service
          dockerfile-language-server
          hadolint
          lua-language-server
          markdown-toc
          markdownlint-cli2
          marksman
          neocmakelsp
          nixd
          nixfmt
          nushell
          prettier
          python3
          ruff
          rust-analyzer
          shellcheck
          shfmt
          statix
          stylua
          taplo
          terraform
          terraform-ls
          tflint
          vscode-extensions.vadimcn.vscode-lldb.adapter
          vscode-langservers-extracted
          vtsls
          yaml-language-server
          yamllint
        ];
        extras = {
          ai.claudecode.enable = true;
          coding = {
            blink.enable = true;
            mini-snippets.enable = true;
            mini-surround.enable = true;
            yanky.enable = true;
          };
          dap = {
            core.enable = true;
            nlua.enable = true;
          };
          editor = {
            dial.enable = true;
            inc-rename.enable = true;
            mini-files.enable = true;
            overseer.enable = true;
          };
          formatting.prettier.enable = true;
          lang = {
            clangd.enable = true;
            cmake.enable = true;
            docker.enable = true;
            git.enable = true;
            json.enable = true;
            markdown.enable = true;
            nix = {
              enable = true;
              config = ''
                local flake = os.getenv("NH_FLAKE")
                local nixd = {}
                if flake then
                  local host = ('(builtins.getFlake "%s").nixosConfigurations."%s"'):format(flake, vim.uv.os_gethostname())
                  nixd = {
                    nixpkgs = { expr = ('import (builtins.getFlake "%s").inputs.nixpkgs { }'):format(flake) },
                    options = {
                      nixos = { expr = host .. ".options" },
                      home_manager = { expr = host .. ".options.home-manager.users.type.getSubOptions [ ]" },
                    },
                  }
                end
                return {
                  "neovim/nvim-lspconfig",
                  opts = {
                    servers = {
                      nil_ls = { enabled = false },
                      nixd = { settings = { nixd = nixd } },
                    },
                  },
                }
              '';
            };
            nushell.enable = true;
            python.enable = true;
            rust.enable = true;
            terraform.enable = true;
            toml.enable = true;
            typescript.enable = true;
            yaml.enable = true;
          };
          linting.eslint.enable = true;
          test.core.enable = true;
          ui.treesitter-context.enable = true;
          util = {
            gh.enable = true;
            mini-hipatterns.enable = true;
            project.enable = true;
            rest.enable = true;
          };
        };
        plugins.bash = ''
          return { "neovim/nvim-lspconfig", opts = { servers = { bashls = {} } } }
        '';
        treesitterParsers = with pkgs.vimPlugins.nvim-treesitter-parsers; [
          awk
          css
          graphql
          http
          ini
          jq
          just
          nu
          udev
          xresources
          zsh
        ];
      };
    };
  flake-file.inputs.lazyvim-nix = {
    inputs = {
      flake-utils.follows = "flake-utils";
      nixpkgs.follows = "nixpkgs";
    };
    url = "github:pfassina/lazyvim-nix";
  };
}
