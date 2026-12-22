{
  description = "Keenan's NixOS configuration";

  # inputs live in .tack (generated from flake-file.inputs by `nix run .#write-tack`)
  outputs =
    { self, ... }@args:
    let
      inputs = (import ./.tack) { overrides = args.tackOverrides or { }; } // {
        inherit self;
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
