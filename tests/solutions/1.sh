# shellcheck shell=bash
kubectl apply -f - <<YAML
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: mariadb, namespace: mariadb}
spec:
  accessModes: [ReadWriteOnce]
  resources: {requests: {storage: 250Mi}}
YAML
sed -i 's/claimName: ""/claimName: mariadb/' ~/mariadb-deploy.yaml
kubectl apply -f ~/mariadb-deploy.yaml
kubectl -n mariadb rollout status deployment/mariadb --timeout=120s
