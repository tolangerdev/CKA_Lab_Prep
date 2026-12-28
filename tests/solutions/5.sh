# shellcheck shell=bash
kubectl apply -f - <<YAML
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata: {name: apache-server, namespace: autoscale}
spec:
  minReplicas: 1
  maxReplicas: 4
  scaleTargetRef: {apiVersion: apps/v1, kind: Deployment, name: apache-deployment}
  behavior: {scaleDown: {stabilizationWindowSeconds: 30}}
  metrics:
    - type: Resource
      resource: {name: cpu, target: {type: Utilization, averageUtilization: 50}}
YAML
# The HPA has to receive real values from metrics-server.
kubectl -n autoscale wait hpa/apache-server --for=condition=ScalingActive --timeout=120s
