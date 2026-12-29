# shellcheck shell=bash
kubectl -n cka-28 get pod analytics -o yaml | sed 's/cpu: "500"/cpu: 100m/' | kubectl replace --force -f -
kubectl label node "$(state NODE)" cka28-disk=ssd
kubectl -n cka-28 patch pod reserved --type=json -p '[{"op":"add","path":"/spec/tolerations/-",
  "value":{"key":"cka-28","operator":"Equal","value":"reserved","effect":"NoSchedule"}}]'
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: cache-pvc, namespace: cka-28}
spec:
  accessModes: [ReadWriteOnce]
  resources: {requests: {storage: 1Gi}}
YAML
