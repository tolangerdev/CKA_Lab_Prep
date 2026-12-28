#!/usr/bin/env bash
# Spielt Aufgabe 15 komplett durch: einrichten, Fehler erkennen, beheben, prüfen.
# Achtung: löscht am Anfang und am Ende den Cluster "cka-lab".
set -euo pipefail
cd "$(dirname "$0")/.."

NODE=cka-lab-control-plane
MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml

./lab down
trap './lab down' EXIT
./lab up

echo "--- Aufgabe 15 einrichten"
./lab start 15
if ./lab check 15; then
  echo "FEHLER: Prüfung besteht, obwohl die Aufgabe ungelöst ist" >&2
  exit 1
fi

echo "--- Aufgabe 15 lösen"
docker exec "$NODE" sed -i '/etcd-servers/s/2380/2379/' "$MANIFEST"
for _ in $(seq 1 36); do
  if ./lab check 15 >/dev/null 2>&1; then
    ./lab check 15
    echo "Smoke-Test bestanden."
    exit 0
  fi
  sleep 5
done
./lab check 15 || true
echo "FEHLER: Aufgabe 15 wurde nicht innerhalb von 3 Minuten gesund" >&2
exit 1
