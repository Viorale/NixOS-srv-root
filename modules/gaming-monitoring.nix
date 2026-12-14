{ config, pkgs, ... }:

# Gaming-Monitoring: misst auf zwei Ebenen, beide per Hotkey gestartet
#
#   1) MangoHud (Performance-Overlay)   -> FPS, Frametimes, CPU/GPU-Last, Temperaturen
#      In-Game:  Shift_L+F2   = Logging an/aus
#                Shift_R+F12  = Overlay ein-/ausblenden
#
#   2) nvidia-smi (NVIDIA-CLI-Tool)     -> GPU-Takt, Watt, Temperatur und WARUM die GPU drosselt
#      Niri:     Mod+Shift+G  = Logging an/aus (Benachrichtigung über Noctalia)
#
# Alle Logs landen in ~/gaming-logs/  (mangohud/ und gpu/)
# Auswertung: MangoHud-CSVs auf https://flightlessmango.com/games/user_benchmarks hochladen

let
  user = "ryuk";
  logDir = "/home/${user}/gaming-logs";

  # --- MangoHud-Konfiguration (gilt für alle Spiele) ---
  mangohudConf = pkgs.writeText "MangoHud.conf" ''
    # Overlay startet versteckt -> stört nicht, loggt aber trotzdem
    no_display
    toggle_hud=Shift_R+F12

    # Was im Overlay angezeigt wird (wenn eingeblendet)
    fps
    frametime
    frame_timing
    cpu_stats
    cpu_temp
    gpu_stats
    gpu_temp
    gpu_core_clock
    gpu_power
    ram
    vram

    # Logging
    output_folder=${logDir}/mangohud
    toggle_logging=Shift_L+F2
    log_interval=100

    # Nicht in Hilfsprogramme laden (gamescope ist selbst eine Vulkan-App)
    blacklist=gamescope,steamwebhelper
  '';

  cpuLog = pkgs.callPackage ../pkgs/cpu-log { };

  # --- Hotkey-Skript für das GPU-Logging ---
  gamingLog = pkgs.writeShellApplication {
    name = "gaming-log";
    runtimeInputs = [
      config.hardware.nvidia.package.bin # liefert nvidia-smi
      pkgs.libnotify # notify-send
      pkgs.util-linux # logger (schreibt ins Journal)
      pkgs.coreutils
    ];
    text = ''
      gpu_dir="${logDir}/gpu"
      cpu_dir="${logDir}/cpu"
      pidfile="''${XDG_RUNTIME_DIR:-/tmp}/gaming-log.pid"inherit;

      is_running() {
        local pid
        [[ -f "$pidfile" ]] || return 1
        read -r pid _ < "$pidfile"
        kill -0 "$pid" 2>/dev/null
      }

      start_log() {
        mkdir -p "$gpu_dir"
        file="$gpu_dir/gpu_$(date +%Y-%m-%d_%H-%M-%S).csv"

        mkdir -p "$gpu_dir" "$cpu_dir"
        stamp="$(date +%Y-%m-%d_%H-%M-%S)"
        file="$gpu_dir/gpu_$stamp.csv"

        nvidia-smi \
          --query-gpu=timestamp,utilization.gpu,clocks.gr,clocks.mem,temperature.gpu,power.draw,power.limit,fan.speed,memory.used,pstate,clocks_event_reasons.sw_power_cap,clocks_event_reasons.sw_thermal_slowdown,clocks_event_reasons.hw_thermal_slowdown \
          --format=csv,nounits \
          --loop-ms=500 \
          --filename="$file" >/dev/null 2>&1 &

        gpu_pid=$!

        cpu-log "$cpu_dir/cpu_$stamp.csv" >/dev/null 2>&1 &
        cpu_pid=$!

        echo "$gpu_pid $cpu_pid" > "$pidfile"
        disown -a

        # Markierung im Journal -> später: journalctl -t gaming-log
        logger -t gaming-log "START $file"
        notify-send -a "Gaming-Log" "GPU-Logging gestartet" "$(basename "$file")
      Im Spiel Shift_L+F2 für MangoHud drücken"
      }

      stop_log() {
        local pids
        read -ra pids < "$pidfile"
        kill "''${pids[@]}" 2>/dev/null || true

        rm -f "$pidfile"
        logger -t gaming-log "STOP"
        notify-send -a "Gaming-Log" "GPU-Logging gestoppt" "Logs in ${logDir}"
      }

      case "''${1:-toggle}" in
        start)  if ! is_running; then start_log; fi ;;
        stop)   if is_running; then stop_log; fi ;;
        status) if is_running; then echo "läuft"; else echo "aus"; fi ;;
        toggle) if is_running; then stop_log; else start_log; fi ;;
        *)      echo "Benutzung: gaming-log [start|stop|status|toggle]"; exit 1 ;;
      esac
    '';
  };
in
{
  environment.systemPackages = [
    pkgs.mangohud
    gamingLog
    pkgs.coreutils
    cpuLog
  ];

  # MangoHud auch innerhalb der Steam-Umgebung (FHS-Container) verfügbar machen
  programs.steam.extraPackages = [ pkgs.mangohud ];

  environment.sessionVariables = {
    MANGOHUD = "1"; # lädt MangoHud in jedes Vulkan-Spiel (inkl. Proton/DXVK)
    MANGOHUD_CONFIGFILE = "${mangohudConf}";
  };

  # Log-Ordner anlegen (MangoHud legt ihn nicht selbst an)
  systemd.tmpfiles.rules = [
    "d ${logDir}          0755 ${user} users -"
    "d ${logDir}/mangohud 0755 ${user} users -"
    "d ${logDir}/gpu      0755 ${user} users -"
    "d ${logDir}/cpu      0755 ${user} users -"
  ];
}
