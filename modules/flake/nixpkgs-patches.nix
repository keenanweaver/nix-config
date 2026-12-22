{
  flake-file.inputs = {
    # https://github.com/NixOS/nixpkgs/pull/593389
    nixpkgs-patch-heroic-1 = {
      flake = false;
      url = "https://github.com/NixOS/nixpkgs/compare/d9475f3f6bcacd364472d34db4fe08a0b72f8573...6dfff1719fa3c791768826b2193694fd8136895c.diff";
    };
  };
}
