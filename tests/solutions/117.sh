# shellcheck shell=bash
kubectl apply -f "$W/policies/$(state CORRECT_FILE)"
kubectl apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: default-deny-ingress, namespace: cka-17-backend}
spec:
  podSelector: {}
  policyTypes: [Ingress]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: default-deny-egress, namespace: cka-17-frontend}
spec:
  podSelector: {}
  policyTypes: [Egress]
  egress:
  - to:
    - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: kube-system}}
    ports:
    - {protocol: UDP, port: 53}
    - {protocol: TCP, port: 53}
  - to:
    - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: cka-17-backend}}
      podSelector: {matchLabels: {app: api}}
    ports:
    - {protocol: TCP, port: 80}
YAML
