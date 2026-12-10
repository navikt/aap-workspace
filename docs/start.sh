#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if [[ -f "$script_dir/.server.pid" || -f "$script_dir/.server.port" ]]; then
  "$script_dir/stop.sh"
fi

nohup node "$script_dir/serve.mjs" >/dev/null 2>&1 </dev/null &
server_pid=$!
sleep 1
if ! kill -0 "$server_pid" 2>/dev/null; then
  printf 'Serveren startet ikke. Er port 5000 allerede i bruk?\n' >&2
  exit 1
fi
pid_tmp="$script_dir/.server.pid.tmp.$$"
port_tmp="$script_dir/.server.port.tmp.$$"
printf '%s\n' "$server_pid" > "$pid_tmp"
printf '5000\n' > "$port_tmp"
mv -- "$pid_tmp" "$script_dir/.server.pid"
mv -- "$port_tmp" "$script_dir/.server.port"
printf 'Dokumentasjon: http://127.0.0.1:5000/ (PID %s)\n' "$server_pid"
