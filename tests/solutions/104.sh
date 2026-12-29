# shellcheck shell=bash
# https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-upgrade/
export DEBIAN_FRONTEND=noninteractive
version="$(state TARGET_NUM)"
apt-get update -qq
apt-mark unhold kubeadm kubelet kubectl
apt-get install -y -qq "kubeadm=$version-*" >/dev/null
# The kernel check fails inside containers, see README.
kubeadm upgrade apply -y "v$version" --ignore-preflight-errors=SystemVerification
kubectl drain controlplane --ignore-daemonsets --delete-emptydir-data
apt-get install -y -qq "kubelet=$version-*" "kubectl=$version-*" >/dev/null
apt-mark hold kubeadm kubelet kubectl
systemctl daemon-reload
systemctl restart kubelet
for _ in $(seq 1 60); do kubectl uncordon controlplane && break; sleep 2; done
