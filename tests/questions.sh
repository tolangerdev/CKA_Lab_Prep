#!/usr/bin/env bash
# Sets up every question in the Docker variant and solves those with a file in tests/solutions.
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
  ./lab check "$1"
}

./lab down
trap './lab down' EXIT
./lab up docker </dev/null

for question in 2 3 4 5 6 7 11 12 13 16 17 18 19; do
  echo "--- Question $question"
  ./lab start "$question" </dev/null
  if [ -f "tests/solutions/$question.sh" ]; then solve "$question"; fi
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
