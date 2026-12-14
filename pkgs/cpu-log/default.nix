{ writeShellApplication, coreutils }:

# Verpackt cpu-log.sh als Befehl "cpu-log"
#   readFile              -> liest das Bash-Skript als Text ein
#   writeShellApplication -> setzt Bash-Pfad, PATH (runtimeInputs) und prüft mit Shellcheck
writeShellApplication {
  name = "cpu-log";
  runtimeInputs = [ coreutils ]; # sleep
  text = builtins.readFile ./cpu-log.sh;
}
