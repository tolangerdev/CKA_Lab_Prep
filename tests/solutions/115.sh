# shellcheck shell=bash
image="$(state IMG)"
kubectl -n cka-15 patch deployment app --patch-file /dev/stdin <<YAML
spec:
  template:
    spec:
      initContainers:
      - name: init-config
        image: $image
        command: [sh, -c, "echo mode=prod > /config/app.conf"]
        volumeMounts: [{name: config, mountPath: /config}]
      - name: log-shipper
        image: $image
        restartPolicy: Always
        command: [tail, -F, /var/log/app/app.log]
        volumeMounts: [{name: logs, mountPath: /var/log/app}]
      containers:
      - name: app
        volumeMounts: [{name: config, mountPath: /config}]
      volumes:
      - {name: config, emptyDir: {}}
YAML
kubectl -n cka-15 rollout status deployment app --timeout=120s
