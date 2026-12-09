#!/usr/bin/env bash
# Print per-pod memory for the apps you want to compare, and the total.
# Needs: kubectl with metrics-server. Read-only: it only runs `kubectl top`.
#
# Usage:
#   NAMESPACE=media APPS="scryer sonarr radarr prowlarr bazarr" ./measure-memory.sh
#   NAMESPACE=media APPS="scryer" ./measure-memory.sh watch 5   # sample every 5 s, keep the peak
set -euo pipefail

NAMESPACE="${NAMESPACE:-YOUR_NAMESPACE}"
APPS="${APPS:-scryer sonarr radarr prowlarr bazarr}"
MODE="${1:-once}"
INTERVAL="${2:-5}"

# Prints "<app> <MiB>" for each pod whose name starts with the app name.
sample() {
  kubectl top pod -n "$NAMESPACE" --no-headers |
    awk -v apps="$APPS" '
      BEGIN { n = split(apps, a, " ") }
      { for (i = 1; i <= n; i++) if (index($1, a[i]) == 1) {
          mem = $3; sub(/Mi$/, "", mem); print a[i], mem } }'
}

if [ "$MODE" = "once" ]; then
  sample | awk '{ printf "%-12s %6d MiB\n", $1, $2; t += $2 } END { printf "%-12s %6d MiB\n", "total", t }'
  exit 0
fi

# watch mode: keep the highest reading seen per app until you press Ctrl+C.
declare -A peak
trap 'echo; for k in "${!peak[@]}"; do printf "%-12s peak %6d MiB\n" "$k" "${peak[$k]}"; done; exit 0' INT
while true; do
  while read -r app mem; do
    [ "$mem" -gt "${peak[$app]:-0}" ] && peak[$app]="$mem"
  done < <(sample)
  sleep "$INTERVAL"
done
