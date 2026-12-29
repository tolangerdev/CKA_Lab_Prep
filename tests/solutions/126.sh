# shellcheck shell=bash
kubectl -n cka-26 delete pvc logs
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: logs, namespace: cka-26}
spec:
  storageClassName: slow
  volumeName: cka-26-pv
  accessModes: [ReadWriteOnce]
  resources: {requests: {storage: 2Gi}}
YAML
kubectl patch pv cka-26-old --type=json -p '[{"op":"remove","path":"/spec/claimRef"}]'
kubectl -n cka-26 wait --for=jsonpath='{.status.phase}'=Bound pvc/logs pvc/reuse --timeout=120s
kubectl -n cka-26 wait --for=condition=Ready pod/logger --timeout=120s
