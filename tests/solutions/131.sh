# shellcheck shell=bash
sed -i 's/kube-schedular/kube-scheduler/; s#/scheduler\.config#/scheduler.conf#' /etc/kubernetes/manifests/kube-scheduler.yaml
kubectl -n cka-31 rollout status deployment app --timeout=300s
