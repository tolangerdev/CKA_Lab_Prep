# shellcheck shell=bash
kubectl annotate storageclass "$(state DEFAULT_SC)" storageclass.kubernetes.io/is-default-class=false --overwrite
# Pods need the default service account, which appears shortly after the namespace.
kubectl -n cka-24 wait --for=create serviceaccount/default --timeout=60s
kubectl apply -f - <<YAML
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: cka-24-fast
  annotations: {storageclass.kubernetes.io/is-default-class: "true"}
provisioner: $(state PROVISIONER)
reclaimPolicy: Retain
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: fast-pvc, namespace: cka-24}
spec:
  accessModes: [ReadWriteOnce]
  resources: {requests: {storage: 1Gi}}
---
apiVersion: v1
kind: Pod
metadata: {name: app, namespace: cka-24}
spec:
  containers:
  - name: app
    image: nginx
    volumeMounts: [{name: html, mountPath: /usr/share/nginx/html}]
  volumes: [{name: html, persistentVolumeClaim: {claimName: fast-pvc}}]
YAML
kubectl -n cka-24 wait --for=condition=Ready pod/app --timeout=180s
