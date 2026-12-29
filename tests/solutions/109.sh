# shellcheck shell=bash
release() {
  kubectl -n cka-09 set image deployment web "$(state CONTAINER)=$1"
  kubectl -n cka-09 annotate deployment web kubernetes.io/change-cause="$2" --overwrite
}
kubectl -n cka-09 patch deployment web \
  -p '{"spec":{"strategy":{"type":"RollingUpdate","rollingUpdate":{"maxSurge":1,"maxUnavailable":0}}}}'
release "$(state NEW_IMG)" "$(state NEW_CAUSE)"
kubectl -n cka-09 rollout status deployment web --timeout=180s
release "$(state BAD_IMG)" "$(state BAD_CAUSE)"
sleep 10
kubectl -n cka-09 rollout undo deployment web
kubectl -n cka-09 rollout status deployment web --timeout=180s
kubectl -n cka-09 rollout history deployment web > "$W/history.txt"
