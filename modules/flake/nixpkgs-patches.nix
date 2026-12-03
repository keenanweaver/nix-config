{
  flake-file.inputs = {
    # https://github.com/NixOS/nixpkgs/pull/595338
    nixpkgs-patch-gsr-bump = {
      flake = false;
      url = "https://github.com/NixOS/nixpkgs/pull/595338.diff";
    };
    # https://github.com/NixOS/nixpkgs/pull/593389
    #nixpkgs-patch-heroic-1 = {
    #  flake = false;
    #  url = "https://github.com/NixOS/nixpkgs/pull/593389.diff";
    #};
    ## https://github.com/NixOS/nixpkgs/pull/593374
    #nixpkgs-patch-heroic-2 = {
    #  flake = false;
    #  url = "https://github.com/NixOS/nixpkgs/pull/593374.diff";
    #};
    # https://github.com/NixOS/nixpkgs/pull/595775
    nixpkgs-patch-irori = {
      flake = false;
      url = "https://github.com/NixOS/nixpkgs/pull/595775.diff";
    };
    # https://github.com/NixOS/nixpkgs/pull/596338
    nixpkgs-patch-quiver = {
      flake = false;
      url = "https://github.com/NixOS/nixpkgs/pull/596338.diff";
    };
  };
}
