#!/usr/bin/env bash
# Sets up, solves and validates the questions in the Docker variant with tests/solutions.
# Usage: tests/questions.sh <prep|labs>     prep = questions 1 to 19, labs = 101 to 132
# Question 15 is covered by tests/smoke.sh. Warning: deletes an existing lab.
set -euo pipefail
cd "$(dirname "$0")/.."

# The questions in "fresh" change nodes, storage or the control plane, so each gets a fresh cluster.
case "${1:-}" in
  prep)
    shared="2 3 4 5 6 7 11 12 13 16 17 18 19"
    fresh="1 10 14"
    ;;
  labs)
    shared="101 102 105 106 107 108 109 110 111 112 114 115 116 117 118 119 120 122 123 125 126 127 128 129 132"
    fresh="103 104 113 121 124 130 131"
    ;;
  *) echo "Usage: tests/questions.sh <prep|labs>" >&2; exit 1 ;;
esac
# Limits the run to some questions, for example: ONLY="103 104" tests/questions.sh labs
if [ -n "${ONLY:-}" ]; then shared="$ONLY" fresh=""; fi

solved=() failed=()

# Runs in the control plane node. "W" and "state" give access to the files and values of a cka-labs question.
# shellcheck disable=SC2016
helpers='set -euo pipefail
W="/root/cka-work/$LAB"
state() { sed -n "s/^$1=//p" "/root/.cka-labs/lab-$LAB.state"; }'

solve() {
  ./lab start "$1" </dev/null || return 1
  if ./lab check "$1" >/dev/null 2>&1; then
    echo "ERROR: question $1 passes although it is unsolved" >&2
    return 1
  fi
  docker exec -w /root -e KUBECONFIG=/etc/kubernetes/admin.conf -e LAB="$(printf '%02d' $(($1 % 100)))" \
    cka-controlplane bash -c "$helpers"$'\n'"$(cat "tests/solutions/$1.sh")" || return 1
  # Replaced pods need up to 30 seconds to disappear, so a failed validation is repeated.
  for _ in 1 2 3 4 5; do
    ./lab check "$1" >/dev/null 2>&1 && break
    sleep 10
  done
  ./lab check "$1"
}

# Continues after a failure, so that one run shows all problems.
run() {
  echo "--- Question $1"
  if solve "$1"; then solved+=("$1"); else echo "ERROR: question $1 failed" >&2; failed+=("$1"); fi
}

./lab down
trap './lab down' EXIT
./lab up docker </dev/null

for question in $shared; do
  run "$question"
  # Frees the node for the next question. Questions 1 to 19 have no cleanup.
  if [ "$question" -gt 100 ]; then
    docker exec -e KUBECONFIG=/etc/kubernetes/admin.conf cka-controlplane /root/cka-labs/cka reset $((question - 100))
  fi
done
docker exec -e KUBECONFIG=/etc/kubernetes/admin.conf cka-controlplane kubectl get pods -A
for question in $fresh; do
  ./lab reset
  run "$question"
done

echo "Solved: ${solved[*]:-none}"
echo "Failed: ${failed[*]:-none}"
[ "${#failed[@]}" -eq 0 ]
