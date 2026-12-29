# shellcheck shell=bash
kubectl -n cka-27 patch deployment api --type=json -p '[
  {"op":"replace","path":"/spec/template/spec/containers/0/command/0","value":"nginx"},
  {"op":"replace","path":"/spec/template/spec/containers/0/env/0/valueFrom/configMapKeyRef/key","value":"log_level"},
  {"op":"replace","path":"/spec/template/spec/containers/0/livenessProbe/httpGet/port","value":80}]'
kubectl -n cka-27 get pod oom -o yaml | sed 's/memory: 32Mi/memory: 128Mi/' | kubectl replace --force -f -
kubectl -n cka-27 rollout status deployment api --timeout=120s
