# shellcheck shell=bash
kubectl apply -f /root/network-policies/network-policy-3.yaml
kubectl -n backend rollout status deployment/backend-deployment --timeout=120s
kubectl -n frontend rollout status deployment/frontend-deployment --timeout=120s
# The policy has to work, not just exist: the frontend gets through, other pods do not.
url="http://backend-service.backend.svc.cluster.local"
kubectl -n frontend exec deployment/frontend-deployment -- curl -fsS --retry 5 --max-time 5 -o /dev/null "$url"
kubectl -n default run stranger --image=curlimages/curl --command -- sleep 600
kubectl -n default wait pod/stranger --for=condition=Ready --timeout=120s
# Exit code 28 is a timeout, so other errors do not count as blocked.
code=0
kubectl -n default exec stranger -- curl -sS --max-time 5 -o /dev/null "$url" || code=$?
kubectl -n default delete pod stranger --now
if [ "$code" -ne 28 ]; then
  echo "ERROR: expected the policy to block other pods, curl ended with $code" >&2
  exit 1
fi
