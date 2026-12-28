#!/usr/bin/env bash
# Sets up, solves and validates every question in the Docker variant with tests/solutions.
# Question 15 is covered by tests/smoke.sh. Warning: deletes an existing lab.
set -euo pipefail
cd "$(dirname "$0")/.."

solve() {
  if ./lab check "$1" >/dev/null 2>&1; then
    echo "ERROR: question $1 passes although it is unsolved" >&2
    return 1
  fi
  { echo 'set -euo pipefail'; cat "tests/solutions/$1.sh"; } |
    docker exec -i -w /root -e KUBECONFIG=/etc/kubernetes/admin.conf cka-controlplane bash -s
  # Replaced pods need up to 30 seconds to disappear, so a failed validation is repeated.
  for _ in 1 2 3 4 5; do
    ./lab check "$1" >/dev/null 2>&1 && break
    sleep 10
  done
  ./lab check "$1"
}

./lab down
trap './lab down' EXIT
./lab up docker </dev/null

for question in 2 3 4 5 6 7 11 12 13 16 17 18 19; do
  echo "--- Question $question"
  ./lab start "$question" </dev/null
  solve "$question"
done
docker exec -e KUBECONFIG=/etc/kubernetes/admin.conf cka-controlplane kubectl get pods -A

# These change nodes or storage for the whole cluster, so each gets a fresh one.
for question in 1 10 14; do
  echo "--- Question $question"
  ./lab reset
  ./lab start "$question" </dev/null
  solve "$question"
done
echo "Question test passed."
