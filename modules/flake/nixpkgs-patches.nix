{
  flake-file.inputs.nixpkgs.patches = [
    # https://github.com/NixOS/nixpkgs/pull/593389 minus its Darwin commit
    "https://github.com/NixOS/nixpkgs/compare/d9475f3f6bcacd364472d34db4fe08a0b72f8573...6dfff1719fa3c791768826b2193694fd8136895c.diff" # heroic
    "https://github.com/NixOS/nixpkgs/pull/606212" # gsr
    # aurelia 0.6.2 and 0.7.0 from master, not yet in nixos-unstable
    "https://github.com/NixOS/nixpkgs/commit/b27e33d6cecab630446265b1d698cbe6042fc072.diff"
    "https://github.com/NixOS/nixpkgs/commit/6ad3b41910d54556fe05c4339e9771f664258885.diff"
    "https://github.com/NixOS/nixpkgs/pull/605696" # aurelia
    "patches/nixpkgs/no-notes-606673.patch" # nightjar
  ];
}
