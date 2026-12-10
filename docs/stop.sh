#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
pid_file="$script_dir/.server.pid"
port_file="$script_dir/.server.port"

if [[ ! -f "$pid_file" || ! -f "$port_file" ]]; then
  printf 'Finner ikke lagret PID og port. Stopper ingen prosess.\n' >&2
  exit 1
fi

read -r server_pid < "$pid_file"
read -r port < "$port_file"
if [[ ! "$server_pid" =~ ^[1-9][0-9]*$ || "$port" != 5000 ]]; then
  printf 'Ugyldig lagret PID eller port. Stopper ingen prosess.\n' >&2
  exit 1
fi

if ! kill -0 "$server_pid" 2>/dev/null; then
  rm -- "$pid_file" "$port_file"
  printf 'Serveren kjører ikke lenger. Fjernet utdaterte PID- og portfiler.\n'
  exit 0
fi

if [[ "$(ps -p "$server_pid" -o args= 2>/dev/null)" != aap-docs-server ]]; then
  printf 'PID %s tilhører ikke aap-docs-server, eller prosessen kan ikke bekreftes. Stopper ingen prosess.\n' "$server_pid" >&2
  exit 1
fi

kill -TERM "$server_pid"
for _ in {1..30}; do
  if ! kill -0 "$server_pid" 2>/dev/null; then
    rm -- "$pid_file" "$port_file"
    printf 'Stoppet aap-docs-server (PID %s, port %s).\n' "$server_pid" "$port"
    exit 0
  fi
  sleep 0.1
done

printf 'PID %s svarer fortsatt. Beholder PID- og portfilene.\n' "$server_pid" >&2
exit 1
