{ pkgs, ... }:

{
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };

  programs.gamescope = {
    enable = true;
    capSysNice = false;
  };

  environment.systemPackages = with pkgs; [
    mangohud
    bottles
    openrgb-with-all-plugins
    i2c-tools
  ];

  services.hardware.openrgb = {
    enable = true;
    package = pkgs.openrgb-with-all-plugins;
    motherboard = "amd"; # ⚠️ ABFRAGE: "amd" oder "intel"? Hängt von deiner CPU ab
  };

  powerManagement.cpuFreqGovernor = "performance";
  programs.gamemode.enable = true;
}
