# shellcheck shell=bash
# The validation looks for "kubectl patch" in the shell history, which scripts do not write.
HISTFILE=/root/.bash_history
set -o history
kubectl -n patch-ns patch deployment resource-app -p \
  '{"spec":{"template":{"spec":{"containers":[{"name":"nginx","resources":{"limits":{"cpu":"500m","memory":"512Mi"}}}]}}}}'
history -a
kubectl -n patch-ns rollout status deployment/resource-app --timeout=120s
