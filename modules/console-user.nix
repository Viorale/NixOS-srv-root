{ ... }:

{
  # --- Benutzer ohne Passwort ---
  users.users.sumano = {
    isNormalUser = true; # UID ≥ 1000, erscheint damit im SDDM-Dropdown
    description = "Sumano"; # wird im Dropdown angezeigt
    hashedPassword = ""; # leeres Passwort
  };

  # SDDM darf leere Passwörter annehmen (PAM-Option "nullok")
  security.pam.services.sddm.allowNullPassword = true;

  # --- Sumano startet immer direkt Big Picture ---
  environment.loginShellInit = ''
    if [ "$USER" = "sumano" ] && [ "$XDG_SESSION_TYPE" = "wayland" ] && [ -z "$BIGPICTURE" ]; then
      exec env BIGPICTURE=1 steam-gamescope
    fi
  '';

  # --- gamescope: nur TV, 4K ---
  programs.steam.gamescopeSession.args = [
    "-O"
    "HDMI-A-2" # nur dieser Ausgang wird benutzt
    "-W"
    "3840"
    "-H"
    "2160" # Auflösung, die an den TV geht
    "-w"
    "3840"
    "-h"
    "2160" # Auflösung, in der Spiele rendern  ← HIER umstellen
    "-r"
    "60" # Bildwiederholrate
  ];
}
