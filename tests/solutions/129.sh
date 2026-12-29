# shellcheck shell=bash
kubectl -n cka-29 patch service web --type=json -p '[
  {"op":"replace","path":"/spec/selector/app","value":"web"},
  {"op":"replace","path":"/spec/ports/0/targetPort","value":80}]'
kubectl -n cka-29 patch deployment web --type=json \
  -p '[{"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/path","value":"/"}]'
kubectl -n cka-29 patch service api --type=json \
  -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":"http"}]'
kubectl -n cka-29 rollout status deployment web --timeout=120s
