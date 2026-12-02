{
  config,
  lib,
  pkgs,
  ...
}:

let
  fggreeter = pkgs.callPackage ../pkgs/fggreeter.nix { };

  # Login nur auf HDMI-A-1: HDMI-A-2 vor dem Greeter abschalten
  greeterStart = pkgs.writeShellScript "fggreeter-start" ''
    ${pkgs.wlr-randr}/bin/wlr-randr --output HDMI-A-1 --off || true
    exec ${fggreeter}/bin/fggreeter \
      --user ryuk \
      --command ${config.programs.niri.package}/bin/niri-session \
      --log-file /var/log/fggreeter/fggreeter.log
  '';
in
{
  services.greetd = {
    enable = true;
    settings.default_session = {
      user = "greeter";
      command = lib.concatStringsSep " " [
        "${pkgs.coreutils}/bin/env"
        "XKB_DEFAULT_LAYOUT=de"
        "WLR_NO_HARDWARE_CURSORS=1"
        "${lib.getExe pkgs.cage} -s --"
        "${greeterStart}"
      ];
    };
  };

  # Logdatei – falls der Greeter abstürzt, steht hier warum
  systemd.tmpfiles.rules = [ "d /var/log/fggreeter 0755 greeter greeter -" ];

  # Schlüsselbund beim Login entsperren (wie bisher)
  security.pam.services.greetd.enableGnomeKeyring = true;
}
