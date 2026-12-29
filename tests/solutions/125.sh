# shellcheck shell=bash
kubectl -n cka-25 apply -f - <<YAML
apiVersion: v1
kind: Service
metadata: {name: web}
spec:
  clusterIP: None
  selector: {app: web}
  ports: [{port: 80}]
---
apiVersion: apps/v1
kind: StatefulSet
metadata: {name: web}
spec:
  serviceName: web
  replicas: 3
  persistentVolumeClaimRetentionPolicy: {whenScaled: Retain, whenDeleted: Delete}
  selector: {matchLabels: {app: web}}
  template:
    metadata: {labels: {app: web}}
    spec:
      initContainers:
      - name: index
        image: $(state BUSYBOX)
        command: [sh, -c, "hostname > /html/index.html"]
        volumeMounts: [{name: data, mountPath: /html}]
      containers:
      - name: nginx
        image: $(state NGINX)
        ports: [{containerPort: 80}]
        volumeMounts: [{name: data, mountPath: /usr/share/nginx/html}]
  volumeClaimTemplates:
  - metadata: {name: data}
    spec:
      accessModes: [ReadWriteOnce]
      resources: {requests: {storage: 1Gi}}
YAML
kubectl -n cka-25 rollout status statefulset web --timeout=240s
kubectl -n cka-25 scale statefulset web --replicas=2
