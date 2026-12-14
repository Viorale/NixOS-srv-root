{ pkgs, ... }:

let
  astronaut = pkgs.sddm-astronaut.override { embeddedTheme = "japanese_aesthetic"; };

  # eigene weston.ini: Tastatur wie bisher + ein Monitor aus
  westonIni = (pkgs.formats.ini { }).generate "weston.ini" {
    keyboard.keymap_layout = "de";
    output = {
      name = "HDMI-A-1"; # ⚠️ ABFRAGE: Anschluss, der AUS sein soll
      mode = "off";
    };
  };

in
{
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true; # Login läuft unter Weston (Wayland), kein X11
    theme = "sddm-astronaut-theme";
    extraPackages = [ astronaut ]; # bringt Qt-Module (svg, multimedia, keyboard) zu SDDM
  };

  environment.systemPackages = [ astronaut ]; # SDDM sucht Themes in /run/current-system/sw/share/sddm/themes
  fonts.packages = [ astronaut ]; # Schrift "Electroharmonix" aus dem Theme

  security.pam.services.sddm.enableGnomeKeyring = true; # optional: Schlüsselbund wie bisher entsperren
}
