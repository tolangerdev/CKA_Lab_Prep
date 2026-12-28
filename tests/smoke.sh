#!/usr/bin/env bash
# Creates the lab, restarts and resets it, then plays a round of the game with question 15.
# Usage: tests/smoke.sh [docker|multipass]
# Warning: deletes an existing lab.
set -euo pipefail
cd "$(dirname "$0")/.."

backend="${1:-docker}"

in_node() {
  local node="$1"
  shift
  if [ "$backend" = docker ]; then docker exec "$node" "$@"; else multipass exec "$node" -- sudo "$@" </dev/null; fi
}

# shellcheck disable=SC2329
finish() {
  local code=$? node
  if [ "$code" -ne 0 ]; then
    echo "--- Diagnostics"
    ./lab status || true
    for node in cka-controlplane cka-node01; do
      in_node "$node" systemctl --failed --no-pager || true
      in_node "$node" crictl ps -a || true
      in_node "$node" journalctl -u kubelet -u containerd -n 40 --no-pager || true
    done
  fi
  ./lab down
  exit "$code"
}

./lab down
trap finish EXIT
./lab up "$backend" </dev/null
./lab status
in_node cka-controlplane crictl ps

echo "--- Restart, as after a reboot of the computer"
if [ "$backend" = docker ]; then
  docker restart cka-controlplane cka-node01 >/dev/null
else
  multipass restart cka-controlplane cka-node01
fi
./lab up </dev/null

echo "--- Reset"
./lab reset
./lab status

echo "--- Play the game"
python3 tests/game.py
echo "Smoke test passed."
