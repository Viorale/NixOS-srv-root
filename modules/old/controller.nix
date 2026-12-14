# modules/controller.nix
# Controller-Umgebung für client-nvidia-ryuk:
# KDE Plasma Bigscreen (TV-Oberfläche) + Steam Big Picture als App
{ config, lib, pkgs, ... }:

let
  # Eigener App-Starter: taucht in Bigscreen als "Steam Big Picture" auf
  # und startet Steam direkt im Big-Picture-Modus (-gamepadui).
  steamBigPicture = pkgs.makeDesktopItem {
    name = "steam-big-picture";
    desktopName = "Steam Big Picture";
    comment = "Steam im Controller-Modus starten";
    exec = "steam -gamepadui";
    icon = "steam";
    categories = [ "Game" ];
  };
in
{
  # ---------------------------------------------------------------
  # KDE Plasma + Bigscreen
  # ---------------------------------------------------------------
  services.desktopManager.plasma6.enable = true;

  # Bigscreen hat (noch) keine eigene NixOS-Option -> manuell einbinden:
  # 1) Session für den Login-Manager / TTY-Start registrieren
  services.displayManager.sessionPackages = [ pkgs.kdePackages.plasma-bigscreen ];

  # 2) Portal-Konfiguration von Bigscreen mitliefern
  #    (Dateidialoge, Bildschirmfreigabe usw. in der Bigscreen-Session)
  xdg.portal.configPackages = [ pkgs.kdePackages.plasma-bigscreen ];

  # ---------------------------------------------------------------
  # Steam
  # ---------------------------------------------------------------
  # Bringt auch die udev-Regeln für Controller mit (hardware.steam-hardware)
  programs.steam.enable = true;

  environment.systemPackages = [
    steamBigPicture
    pkgs.kdePackages.plasma-bigscreen   # die Bigscreen-Oberfläche selbst
  ];

  # ---------------------------------------------------------------
  # 8BitDo-Controller per Bluetooth
  # ---------------------------------------------------------------
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
}
