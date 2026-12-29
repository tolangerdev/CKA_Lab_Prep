# shellcheck shell=bash
dir="$(ssh node01 awk "'/staticPodPath/ {print \$2}'" /var/lib/kubelet/config.yaml)"
# The values are meant to be filled in here, not on the worker.
# shellcheck disable=SC2029,SC2087
ssh node01 tee "$dir/static-web.yaml" <<YAML
apiVersion: v1
kind: Pod
metadata:
  # The validation does not recognize the short form {name: static-web, ...}.
  name: static-web
  namespace: cka-08
  labels: {tier: static}
spec:
  containers:
  - name: web
    image: $(state IMAGE)
    ports: [{containerPort: 80}]
    resources: {requests: {cpu: 50m}}
YAML
for _ in $(seq 1 60); do kubectl -n cka-08 get pod static-web-node01 >/dev/null 2>&1 && break; sleep 2; done
kubectl -n cka-08 wait --for=condition=Ready pod/static-web-node01 --timeout=120s
