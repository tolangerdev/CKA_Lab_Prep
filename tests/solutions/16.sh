# shellcheck shell=bash
kubectl -n relative patch deployment nodeport-deployment -p \
  '{"spec":{"template":{"spec":{"containers":[{"name":"nginx","ports":[{"name":"http","containerPort":80,"protocol":"TCP"}]}]}}}}'
kubectl apply -f - <<YAML
apiVersion: v1
kind: Service
metadata: {name: nodeport-service, namespace: relative}
spec:
  type: NodePort
  selector: {app: nodeport-deployment}
  ports: [{name: http, port: 80, targetPort: 80, nodePort: 30080}]
YAML
kubectl -n relative rollout status deployment/nodeport-deployment --timeout=120s
curl -fsS --retry 5 --retry-connrefused -o /dev/null http://node01:30080
