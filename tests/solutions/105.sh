# shellcheck shell=bash
cd "$W" || exit
helm install web ./webapp -n cka-05 --set replicaCount=2,service.type=NodePort
helm upgrade web ./webapp -n cka-05 --reuse-values --set image.tag="$(state NEW_TAG)"
helm rollback web 1 -n cka-05
helm get values web -n cka-05 > web-values.yaml
helm template preview ./webapp -n cka-05 --set replicaCount=3,service.port=8080 > rendered.yaml
