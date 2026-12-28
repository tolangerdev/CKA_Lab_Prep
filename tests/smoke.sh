#!/usr/bin/env bash
# Runs question 15 end to end: set up, detect the fault, fix it, validate.
# Warning: deletes the cluster "cka-lab" at the start and at the end.
set -euo pipefail
cd "$(dirname "$0")/.."

NODE=cka-lab-control-plane
MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml

./lab down
trap './lab down' EXIT
./lab up

echo "--- Set up question 15"
./lab start 15
if ./lab check 15; then
  echo "ERROR: validation passes although the question is unsolved" >&2
  exit 1
fi

echo "--- Solve question 15"
docker exec "$NODE" sed -i '/etcd-servers/s/2380/2379/' "$MANIFEST"
for _ in $(seq 1 36); do
  if ./lab check 15 >/dev/null 2>&1; then
    ./lab check 15
    echo "Smoke test passed."
    exit 0
  fi
  sleep 5
done
./lab check 15 || true
echo "ERROR: question 15 did not become healthy within 3 minutes" >&2
exit 1
