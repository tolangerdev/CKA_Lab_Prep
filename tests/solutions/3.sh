# shellcheck shell=bash
kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: wordpress, labels: {app: wordpress}}
spec:
  replicas: 1
  selector: {matchLabels: {app: wordpress}}
  template:
    metadata: {labels: {app: wordpress}}
    spec:
      volumes: [{name: logs, emptyDir: {}}]
      containers:
        - name: wordpress
          image: wordpress:php8.2-apache
          command: [/bin/sh, -c, "while true; do echo 'WordPress is running...' >> /var/log/wordpress.log; sleep 5; done"]
          ports: [{containerPort: 80}]
          volumeMounts: [{name: logs, mountPath: /var/log}]
        - name: sidecar
          image: busybox:stable
          command: [/bin/sh, -c, tail -F /var/log/wordpress.log]
          volumeMounts: [{name: logs, mountPath: /var/log}]
YAML
kubectl rollout status deployment/wordpress --timeout=180s
