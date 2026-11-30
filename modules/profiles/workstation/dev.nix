{
  flake.modules.homeManager.profile-workstation =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        bash-language-server
        codeium
        comma
        deadnix
        just
        manix
        mdformat
        nix-inspect
        nix-update
        nixd
        nixfmt
        nixos-shell
        nixpkgs-review
        nsis
        nvd
        optnix
        powershell
        regex-tui
        seer
        shellcheck
        shellharden
        shfmt
        statix
      ];
    };
}
