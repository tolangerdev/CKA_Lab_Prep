#!/usr/bin/env bash
# Restarts and resets the lab, then runs question 15: set up, detect the fault, fix it, validate.
# Warning: deletes the lab at the start and at the end.
set -euo pipefail
cd "$(dirname "$0")/.."

NODE=cka-lab-control-plane
MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml

./lab down
trap './lab down' EXIT
./lab up

echo "--- Restart, as after a reboot of the computer"
docker restart cka-lab >/dev/null
./lab up
./lab status
docker exec cka-lab kubectl get nodes
./lab reset

echo "--- Set up question 15"
./lab start 15
if ./lab check 15; then
  echo "ERROR: validation passes although the question is unsolved" >&2
  exit 1
fi

echo "--- Solve question 15"
docker exec cka-lab docker exec "$NODE" sed -i '/etcd-servers/s/2380/2379/' "$MANIFEST"
for _ in $(seq 1 36); do
  if ./lab check 15 >/dev/null 2>&1; then
    ./lab check 15
    echo "--- Play the game"
    python3 tests/game.py
    echo "Smoke test passed."
    exit 0
  fi
  sleep 5
done
./lab check 15 || true
echo "ERROR: question 15 did not become healthy within 3 minutes" >&2
exit 1
