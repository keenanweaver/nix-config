{ inputs, ... }:
let
  nibFor = pkgs: inputs.nib.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  flake.modules.homeManager = {
    profile-desktop =
      { pkgs, ... }:
      {
        # runs alongside nixd, which keeps option completion
        programs.lazyvim.plugins.nib = ''
          return {
            "neovim/nvim-lspconfig",
            opts = {
              servers = {
                nib = {
                  cmd = { "${pkgs.lib.getExe (nibFor pkgs)}", "lsp" },
                  filetypes = { "nix" },
                  root_markers = { ".nib.toml", "flake.nix", ".git" },
                },
              },
            },
          }
        '';
      };
    profile-workstation =
      { pkgs, ... }:
      {
        home.packages = [ (nibFor pkgs) ];
      };
  };
  flake-file.inputs.nib = {
    inputs.nixpkgs.follows = "nixpkgs";
    url = "github:manic-systems/nib";
  };
}
