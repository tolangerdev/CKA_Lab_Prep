# shellcheck shell=bash
kubectl taint node node01 PERMISSION=granted:NoSchedule
kubectl apply -f - <<YAML
apiVersion: v1
kind: Pod
metadata: {name: tolerating}
spec:
  nodeName: node01
  containers: [{name: web, image: nginx}]
  tolerations: [{key: PERMISSION, value: granted, effect: NoSchedule}]
YAML
kubectl wait pod/tolerating --for=condition=Ready --timeout=120s
