{ inputs, ... }:
{
  flake.modules.nixos.profile-base = { ... }: {
    imports = [
      inputs.nyx.nixosModules.default
    ];
  };
  flake-file.inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    nyx = {
      inputs.home-manager.follows = "home-manager";
      url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    };
  };
}
