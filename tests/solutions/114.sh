# shellcheck shell=bash
highest="$(kubectl get priorityclass -o custom-columns=NAME:.metadata.name,VALUE:.value --no-headers |
  grep -v '^system-' | awk '{print $2}' | sort -n | tail -1)"
kubectl create priorityclass cka-14-high --value=$((highest - 1)) --preemption-policy=PreemptLowerPriority
kubectl -n cka-14 patch deployment critical-app \
  -p '{"spec":{"template":{"spec":{"priorityClassName":"cka-14-high"}}}}'
kubectl -n cka-14 rollout status deployment critical-app --timeout=120s
kubectl get priorityclass --sort-by=.value > "$W/pcs.txt"
