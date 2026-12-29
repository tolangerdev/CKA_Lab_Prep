# shellcheck shell=bash
cd "$W" || exit
# Metrics are averages, so they need a moment to show the real order.
for _ in $(seq 1 60); do
  kubectl top pod -n cka-32 --sort-by=cpu --no-headers | awk 'NR == 1 {print $1}' > top-pod.txt || true
  grep '^worker-b' top-pod.txt >/dev/null && break
  sleep 5
done
kubectl -n cka-32 logs multi -c audit > audit.log
# Right after a restart, the previous log can be missing although the command succeeds.
for _ in $(seq 1 30); do
  kubectl -n cka-32 logs crasher --previous > crash.log && grep fatal crash.log && break
  sleep 5
done
kubectl -n cka-32 get pod crasher \
  -o jsonpath='{.status.containerStatuses[0].lastState.terminated.exitCode}' > exit-code.txt
kubectl -n cka-32 get events --sort-by=.metadata.creationTimestamp > events.txt
