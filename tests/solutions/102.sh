# shellcheck shell=bash
kubectl -n cka-02 create serviceaccount deploy-bot
kubectl apply -f - <<'YAML'
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata: {name: cka-02-deploy-manager}
rules:
- {apiGroups: [apps], resources: [deployments], verbs: [get, list, watch, create, update, patch, delete]}
- {apiGroups: [""], resources: [pods], verbs: [get, list]}
YAML
kubectl -n cka-02 create rolebinding deploy-bot-binding --clusterrole=cka-02-deploy-manager --serviceaccount=cka-02:deploy-bot
kubectl -n cka-02 create deployment bot --image="$(state IMAGE)" -- sleep 3600
kubectl -n cka-02 set serviceaccount deployment bot deploy-bot
kubectl -n cka-02 patch serviceaccount default -p '{"automountServiceAccountToken": false}'
kubectl -n cka-02 rollout status deployment bot --timeout=120s
# "can-i" exits with an error when the answer is no.
kubectl -n cka-02 auth can-i list secrets --as=system:serviceaccount:cka-02:deploy-bot > "$W/secrets-access.txt" || true
