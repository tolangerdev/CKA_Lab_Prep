# shellcheck shell=bash
kubectl create priorityclass high-priority --value=999
kubectl -n priority patch deployment busybox-logger -p \
  '{"spec":{"template":{"spec":{"priorityClassName":"high-priority"}}}}'
kubectl -n priority rollout status deployment/busybox-logger --timeout=120s
