# shellcheck shell=bash
kubectl -n cka-11 set resources deployment php --requests=cpu=100m --limits=cpu=200m
kubectl apply -f - <<'YAML'
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata: {name: php, namespace: cka-11}
spec:
  scaleTargetRef: {apiVersion: apps/v1, kind: Deployment, name: php}
  minReplicas: 2
  maxReplicas: 6
  metrics:
  - type: Resource
    resource:
      name: cpu
      target: {type: Utilization, averageUtilization: 60}
  behavior:
    scaleDown: {stabilizationWindowSeconds: 120}
    scaleUp:
      policies: [{type: Pods, value: 2, periodSeconds: 60}]
YAML
kubectl -n cka-11 wait --for=condition=ScalingActive hpa/php --timeout=240s
kubectl -n cka-11 rollout status deployment php --timeout=120s
