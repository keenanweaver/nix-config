{
  flake.modules.nixos.profile-workstation =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.signal-desktop ];
      xdg.mime.defaultApplications = {
        "x-scheme-handler/sgnl" = "signal.desktop";
        "x-scheme-handler/signalcaptcha" = "signal.desktop";
      };
    };
}
