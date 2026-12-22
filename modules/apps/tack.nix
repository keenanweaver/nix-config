{
  flake.modules.homeManager.profile-base =
    { pkgs, ... }:
    {
      home = {
        packages = [ pkgs.tack ];
        sessionVariables.TACK_NIX_CONF_TOKENS = "1";
      };
    };
}
