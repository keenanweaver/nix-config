{ inputs, ... }:
{
  flake.modules.homeManager.profile-workstation =
    {
      lib,
      pkgs,
      ...
    }:
    let
      # One fastmcp 3 test fails; drop with https://github.com/NixOS/nixpkgs/pull/563493
      mcp-nixos = pkgs.mcp-nixos.override {
        python3Packages = pkgs.python3Packages.overrideScope (
          _: prev: {
            fastmcp = prev.fastmcp.overridePythonAttrs (old: {
              disabledTests = old.disabledTests ++ [ "test_storage_data_structure" ];
            });
          }
        );
      };
    in
    {
      programs = {
        claude-code = {
          enable = true;
          package = inputs.llm-agents-nix.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;
          enableMcpIntegration = true;
          settings = {
            includeCoAuthoredBy = false;
            theme = "dark";
          };
        };
        mcp = {
          enable = true;
          servers.nix.command = lib.getExe mcp-nixos;
        };
      };
    };
  flake-file.inputs.llm-agents-nix = {
    inputs = {
      flake-parts.follows = "flake-parts";
      systems.follows = "flake-utils/systems";
    };
    url = "github:numtide/llm-agents.nix";
  };
}
