{
  configurations.nixos.nixos-htpc.module =
    {
      lib,
      pkgs,
      ...
    }:
    {
      boot.extraModprobeConfig = ''
        options cfg80211 ieee80211_regdom=US
      '';
      environment.systemPackages = [ pkgs.iw ];
      programs.steam.client = {
        games."250820".beta = "beta";
        switches.vrlinkforceenable = true; # otherwise Linux hosts only offer the Frame 2D streaming
      };
      services.udev.extraRules = ''
        ACTION!="remove", SUBSYSTEM=="net", ENV{ID_NET_DRIVER}=="rtw89_8852cu", RUN+="${lib.getExe pkgs.iw} dev %k set power_save off"
      '';
    };
}
