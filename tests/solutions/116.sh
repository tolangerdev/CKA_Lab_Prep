# shellcheck shell=bash
kubectl -n cka-16 apply -f - <<YAML
apiVersion: v1
kind: Service
metadata: {name: shop}
spec:
  selector: {app: shop}
  ports: [{port: 8080, targetPort: http}]
---
apiVersion: v1
kind: Service
metadata: {name: shop-np}
spec:
  type: NodePort
  selector: {app: shop}
  ports: [{port: 80, targetPort: http, nodePort: $(state NODEPORT)}]
YAML
kubectl -n cka-16 expose pod legacy --name=legacy-svc --port=8000 --target-port=80
sleep 3
kubectl -n cka-16 get endpointslices -l kubernetes.io/service-name=shop \
  -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{"\n"}{end}' > "$W/endpoints.txt"
