# shellcheck shell=bash
kubectl scale deployment wordpress --replicas 0
resources='{"requests":{"cpu":"150m","memory":"250Mi"},"limits":{"cpu":"160m","memory":"300Mi"}}'
kubectl patch deployment wordpress -p \
  '{"spec":{"template":{"spec":{"initContainers":[{"name":"init-setup","resources":'"$resources"'}],"containers":[{"name":"wordpress","resources":'"$resources"'}]}}}}'
kubectl scale deployment wordpress --replicas 3
kubectl rollout status deployment/wordpress --timeout=180s
