{
  flake.modules.homeManager.profile-base =
    { pkgs, ... }:
    {
      home = {
        packages = [ pkgs.tack ];
        # lets tack use nix.conf access-tokens, avoiding GitHub's anonymous rate limit
        sessionVariables.TACK_NIX_CONF_TOKENS = "1";
      };
    };
}
