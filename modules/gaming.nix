{ pkgs, ... }:

{
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
  };

  programs.gamescope = {
    enable = true;
    capSysNice = false;
  };

  environment.systemPackages = with pkgs; [
    mangohud
    bottles
  ];

  powerManagement.cpuFreqGovernor = "performance";
  programs.gamemode.enable = true;
}
