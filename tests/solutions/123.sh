# shellcheck shell=bash
kubectl apply -f - <<YAML
apiVersion: v1
kind: PersistentVolume
metadata: {name: cka-23-pv}
spec:
  capacity: {storage: 1Gi}
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual
  hostPath: {path: /mnt/cka-23, type: DirectoryOrCreate}
  nodeAffinity:
    required:
      nodeSelectorTerms:
      - matchExpressions: [{key: kubernetes.io/hostname, operator: In, values: ["$(state NODE_HOST)"]}]
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: data, namespace: cka-23}
spec:
  storageClassName: manual
  volumeName: cka-23-pv
  accessModes: [ReadWriteOnce]
  resources: {requests: {storage: 500Mi}}
---
apiVersion: v1
kind: Pod
metadata: {name: writer, namespace: cka-23}
spec:
  containers:
  - name: writer
    image: $(state BUSYBOX)
    command: [sh, -c, "echo 'hello from cka-23' > /data/message.txt && sleep 3600"]
    volumeMounts: [{name: data, mountPath: /data}]
  volumes: [{name: data, persistentVolumeClaim: {claimName: data}}]
---
apiVersion: v1
kind: Pod
metadata: {name: reader, namespace: cka-23}
spec:
  containers:
  - name: reader
    image: $(state BUSYBOX)
    command: [sleep, "3600"]
    volumeMounts: [{name: data, mountPath: /input, readOnly: true}]
  volumes: [{name: data, persistentVolumeClaim: {claimName: data}}]
YAML
kubectl -n cka-23 wait --for=condition=Ready pod/writer pod/reader --timeout=120s
