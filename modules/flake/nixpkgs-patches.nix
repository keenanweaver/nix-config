{
  flake-file.inputs = {
    # https://github.com/NixOS/nixpkgs/pull/593389
    nixpkgs-patch-heroic-1 = {
      flake = false;
      url = "https://github.com/NixOS/nixpkgs/pull/593389.diff";
    };
  };
}
