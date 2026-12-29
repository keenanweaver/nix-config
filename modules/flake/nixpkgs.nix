{ inputs, ... }:
{
  flake.modules.nixos.profile-base =
    { lib, config, ... }:
    {
      config.nixpkgs.config = {
        inherit (config.my) permittedInsecurePackages;
        allowUnfree = true;
      };
      options.my.permittedInsecurePackages = lib.mkOption {
        default = [ ];
        type = lib.types.listOf lib.types.str;
      };
    };
  perSystem =
    { system, ... }:
    {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [ inputs.nyx.overlays.default ];
      };
    };
  flake-file.inputs.nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
}
