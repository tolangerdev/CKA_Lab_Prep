# shellcheck shell=bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: LimitRange
metadata: {name: defaults, namespace: cka-12}
spec:
  limits:
  - type: Container
    default: {cpu: 200m, memory: 256Mi}
    defaultRequest: {cpu: 100m, memory: 128Mi}
    max: {cpu: 800m, memory: 1Gi}
YAML
kubectl -n cka-12 scale deployment wordpress --replicas=0
resources='{"requests":{"cpu":"300m","memory":"320Mi"},"limits":{"cpu":"600m","memory":"600Mi"}}'
kubectl -n cka-12 patch deployment wordpress -p "{\"spec\":{\"template\":{\"spec\":{
  \"initContainers\":[{\"name\":\"init-wp\",\"resources\":$resources}],
  \"containers\":[{\"name\":\"wordpress\",\"resources\":$resources}]}}}}"
kubectl -n cka-12 scale deployment wordpress --replicas=3
kubectl -n cka-12 rollout status deployment wordpress --timeout=180s
