# shellcheck shell=bash
kubectl -n cka-10 create configmap app-config --from-literal=APP_MODE=production \
  --from-literal=APP_COLOR=blue --from-file="$W/app.properties"
kubectl -n cka-10 create secret generic db-creds --from-literal=DB_USER=admin \
  --from-literal=DB_PASSWORD=Sup3rS3cret-10
kubectl apply -f - <<YAML
apiVersion: v1
kind: ConfigMap
metadata: {name: frozen, namespace: cka-10}
immutable: true
data: {release: v1}
---
apiVersion: v1
kind: Pod
metadata: {name: app, namespace: cka-10}
spec:
  containers:
  - name: app
    image: $(state IMG)
    command: [sleep, "3600"]
    env:
    - name: MODE
      valueFrom: {configMapKeyRef: {name: app-config, key: APP_MODE}}
    envFrom:
    - secretRef: {name: db-creds}
    volumeMounts:
    - {name: config, mountPath: /etc/app}
    - {name: secret, mountPath: /etc/db, readOnly: true}
  volumes:
  - name: config
    configMap:
      name: app-config
      items: [{key: app.properties, path: settings.conf}]
  - name: secret
    secret: {secretName: db-creds, defaultMode: 0400}
YAML
kubectl -n cka-10 wait --for=condition=Ready pod/app --timeout=120s
