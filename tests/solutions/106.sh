# shellcheck shell=bash
mkdir -p "$W/overlays/prod"
cat > "$W/overlays/prod/kustomization.yaml" <<YAML
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: cka-06
namePrefix: prod-
resources: [../../base]
labels:
- pairs: {env: prod}
  includeTemplates: true
replicas:
- {name: api, count: 3}
images:
- {name: "$(state BASE_REPO)", newName: "$(state NEW_REPO)", newTag: "$(state NEW_TAG)"}
configMapGenerator:
- name: api-config
  literals: [LOG_LEVEL=warn]
patches:
- target: {kind: Deployment, name: api}
  patch: |
    - op: add
      path: /spec/template/spec/containers/0/envFrom
      value: [{configMapRef: {name: api-config}}]
YAML
kubectl apply -k "$W/overlays/prod"
kubectl -n cka-06 rollout status deployment prod-api --timeout=180s
