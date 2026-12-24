{
  flake.modules.nixos.profile-base =
    { lib, ... }:
    {
      nixpkgs.overlays = lib.mkAfter [
        (
          final: _prev:
          lib.genAttrs [ "recomplauncher" "recomplauncher-unwrapped" ] (
            name: final.callPackage "${final.path}/pkgs/by-name/re/${name}/package.nix" { }
          )
        )
      ];
    };
}
