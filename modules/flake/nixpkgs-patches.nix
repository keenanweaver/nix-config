{
  flake-file.inputs.nixpkgs.patches = [
    # https://github.com/NixOS/nixpkgs/pull/593389 minus its Darwin commit
    "https://github.com/NixOS/nixpkgs/compare/d9475f3f6bcacd364472d34db4fe08a0b72f8573...6dfff1719fa3c791768826b2193694fd8136895c.diff" # heroic
    "https://github.com/NixOS/nixpkgs/pull/606692" # xpadneo
    "https://github.com/NixOS/nixpkgs/pull/608561" # svg-py
    "https://github.com/NixOS/nixpkgs/pull/609134" # fast-mcp
  ];
}
