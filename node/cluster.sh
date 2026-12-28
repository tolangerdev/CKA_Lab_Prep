#!/usr/bin/env bash
# Creates the Kubernetes cluster with kubeadm. Runs as root in the control plane node.
# Usage: cluster.sh <ip address of the control plane>
set -euo pipefail

CALICO="v3.33.1"
LOCAL_PATH="v0.0.39"
export KUBECONFIG=/etc/kubernetes/admin.conf

# In Docker the resolver of the container does not work for pods, so a separate file is used.
resolv=""
[ ! -f /etc/kubelet-resolv.conf ] || resolv="resolvConf: /etc/kubelet-resolv.conf"

cat > /root/kubeadm.yaml <<YAML
# https://kubernetes.io/docs/reference/config-api/kubeadm-config.v1beta4/
apiVersion: kubeadm.k8s.io/v1beta4
kind: InitConfiguration
localAPIEndpoint:
  advertiseAddress: $1
nodeRegistration:
  name: controlplane
---
apiVersion: kubeadm.k8s.io/v1beta4
kind: ClusterConfiguration
kubernetesVersion: $(kubeadm version -o short)
networking:
  podSubnet: 10.244.0.0/16
---
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
cgroupDriver: systemd
failSwapOn: false
${resolv}
---
apiVersion: kubeproxy.config.k8s.io/v1alpha1
kind: KubeProxyConfiguration
conntrack:
  maxPerCore: 0
YAML

echo "==> Creating the cluster with kubeadm"
kubeadm init --config /root/kubeadm.yaml --ignore-preflight-errors=SystemVerification,Swap,Mem

echo "==> Installing the pod network (Calico) and storage"
# VXLAN mode as described in
# https://docs.tigera.io/calico/latest/networking/configuring/vxlan-ipip
curl -fsSL --retry 5 --retry-connrefused "https://raw.githubusercontent.com/projectcalico/calico/${CALICO}/manifests/calico.yaml" |
  sed -e 's/calico_backend: "bird"/calico_backend: "vxlan"/' \
      -e '/- --bird-live/d' -e '/- --bird-ready/d' \
      -e '/name: CALICO_IPV4POOL_IPIP/{n;s/Always/Never/}' \
      -e '/name: CALICO_IPV4POOL_VXLAN/{n;s/Never/Always/}' |
  kubectl apply --server-side -f - >/dev/null
curl -fsSL --retry 5 --retry-connrefused "https://raw.githubusercontent.com/rancher/local-path-provisioner/${LOCAL_PATH}/deploy/local-path-storage.yaml" |
  kubectl apply -f - >/dev/null
kubectl annotate storageclass local-path storageclass.kubernetes.io/is-default-class=true >/dev/null
