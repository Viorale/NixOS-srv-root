#!/usr/bin/env bash
# cpu-log – loggt Last und Takt PRO CPU-KERN als CSV
#
# Benutzung:  cpu-log <ausgabe.csv> [intervall_sekunden]
# Direkt testen (ohne Rebuild):
#   bash pkgs/cpu-log/cpu-log.sh /tmp/test.csv
#   tail -f /tmp/test.csv            (in einem zweiten Terminal)
set -euo pipefail

out="${1:?Benutzung: cpu-log <ausgabe.csv> [intervall_sekunden]}"
interval="${2:-1}"

# Merkzettel: Zählerstände der letzten Runde, pro Kern
declare -a prev_total prev_idle

# sample init  -> nur Zählerstände merken
# sample write -> Differenz berechnen und als CSV ausgeben
sample() {
  local mode="$1" ts name user nice system idle iowait irq softirq steal
  local i total idle_now dt di load khz mhz
  printf -v ts '%(%Y-%m-%d %H:%M:%S)T' -1

  #   cpu3  52310 120 9870 801234 1530 0 410 0 0 0
  #   name  user nice system idle iowait irq softirq steal guest guest_nice
  while read -r name user nice system idle iowait irq softirq steal _; do
    [[ $name == cpu[0-9]* ]] || continue # Summenzeile "cpu" überspringen
    i=${name#cpu}                        # "cpu3" -> "3"

    total=$((user + nice + system + idle + iowait + irq + softirq + steal))

    # >>> LÜCKE 1: Welche Felder bedeuten "der Kern hat NICHTS gerechnet"? <<<
    idle_now=$((idle + iowait))

    dt=$((total - ${prev_total[i]:-0}))
    di=$((idle_now - ${prev_idle[i]:-0}))

    # >>> LÜCKE 3: Was muss sich das Skript für die NÄCHSTE Runde merken? <<<
    prev_total[i]=$total
    prev_idle[i]=$idle_now

    [[ $mode == write ]] || continue
    ((dt > 0)) || continue

    # >>> LÜCKE 2: Last in Prozent aus dt (alle Ticks) und di (Leerlauf-Ticks) <<<
    load=$((100 * (dt - di) / dt))

    # Aktueller Takt; der Kernel liefert kHz
    { read -r khz <"/sys/devices/system/cpu/cpu$i/cpufreq/scaling_cur_freq"; } 2>/dev/null || khz=0
    mhz=$((khz / 1000))

    echo "$ts,$i,$load,$mhz"
  done </proc/stat
}

echo "timestamp,core,load_pct,mhz" >"$out"
sample init
while sleep "$interval"; do
  sample write >>"$out"
done
