{ inputs, ... }:
{
  flake.modules = {
    homeManager.profile-gaming =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [ irori ];
      };
    nixos.profile-gaming.nixpkgs.overlays = [
      (
        final: prev:
        let
          upstream = inputs.irori.packages.${prev.stdenv.hostPlatform.system};
        in
        {
          irori = upstream.irori.override { inherit (final) irori-unwrapped; };
          irori-unwrapped = upstream.irori-unwrapped.override { inherit (final) aurelia umu-launcher; };
        }
      )
    ];
  };
  flake-file.inputs.irori = {
    inputs.nixpkgs.follows = "nixpkgs";
    url = "github:irori-app/irori";
  };
}
