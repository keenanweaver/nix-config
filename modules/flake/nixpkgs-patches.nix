{
  flake-file.inputs = {
    nixpkgs-patch-aurelia = {
      flake = false;
      url = "https://github.com/NixOS/nixpkgs/pull/600854.diff";
    };
    nixpkgs-patch-gsr = {
      flake = false;
      url = "https://github.com/NixOS/nixpkgs/pull/600847.diff";
    };
    # https://github.com/NixOS/nixpkgs/pull/593389
    nixpkgs-patch-heroic-1 = {
      flake = false;
      url = "https://github.com/NixOS/nixpkgs/pull/593389.diff";
    };
    nixpkgs-patch-irori = {
      flake = false;
      url = "https://github.com/NixOS/nixpkgs/pull/600858.diff";
    };
  };
}
