{ inputs, config, ... }:
{
  imports = [
    inputs.flake-file.flakeModules.tack
    inputs.flake-file.flakeModules.import-tree
    inputs.flake-parts.flakeModules.modules
  ];
  perSystem =
    { pkgs, ... }:
    {
      packages = {
        write-lock = config.flake-file.apps.write-lock pkgs;
        write-tack = config.flake-file.apps.write-tack pkgs;
      };
    };
  flake-file = {
    inputs = {
      flake-file.url = "github:denful/flake-file";
      flake-parts = {
        inputs.nixpkgs-lib.follows = "nixpkgs";
        url = "github:hercules-ci/flake-parts";
      };
      import-tree.url = "github:denful/import-tree";
    };
    # tack can't follow nested inputs, e.g. nixos-plymouth's nixos-branding
    tack.allFollow = {
      flake-compat = "flake-compat";
      git-hooks-nix = [
        "git-hooks"
        "pre-commit-hooks"
      ];
      treefmt-nix = "treefmt-nix";
    };
  };
}
