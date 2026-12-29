# shellcheck shell=bash
kubectl -n cka-22 apply -f - <<YAML
apiVersion: v1
kind: Service
metadata: {name: db}
spec:
  clusterIP: None
  selector: {app: db}
  ports: [{port: 80}]
---
apiVersion: v1
kind: Service
metadata: {name: db-read}
spec:
  selector: {app: db}
  ports: [{port: 80}]
---
apiVersion: apps/v1
kind: StatefulSet
metadata: {name: db}
spec:
  serviceName: db
  replicas: 3
  podManagementPolicy: Parallel
  selector: {matchLabels: {app: db}}
  template:
    metadata: {labels: {app: db}}
    spec:
      containers:
      - {name: db, image: "$(state IMAGE)", ports: [{containerPort: 80}]}
YAML
kubectl -n cka-22 rollout status statefulset db --timeout=180s
echo "db-1.db.cka-22.svc.$(state CLUSTER_DOMAIN)" > "$W/pod1-fqdn.txt"
