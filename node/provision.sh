#!/usr/bin/env bash
# Turns a plain Ubuntu machine into a Kubernetes node. Runs as root, both in the
# Docker image build and in the Multipass VMs.
# Follows https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/
set -euo pipefail

KUBERNETES="${KUBERNETES:-v1.37}"
HELM="${HELM:-v3.22.2}"
# Pinned commit of the practice repo, so its scripts cannot change unnoticed.
PREP_REF="${PREP_REF:-fae0c1b6f889400ac9f1e69104f21182b639a9fe}"
PREP_URL="https://github.com/markdjones82/CKA-PREP-2025-v2.git"
PREP_DIR="/root/CKA-PREP-2025-v2"

export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq --no-install-recommends \
  bash-completion ca-certificates conntrack containerd curl ethtool git gpg iproute2 \
  iptables iputils-ping kmod less openssl python3 socat sudo vim wget >/dev/null

echo "==> Installing kubeadm, kubelet and kubectl ${KUBERNETES}"
mkdir -p /etc/apt/keyrings
curl -fsSL --retry 5 --retry-connrefused "https://pkgs.k8s.io/core:/stable:/${KUBERNETES}/deb/Release.key" |
  gpg --batch --yes --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/${KUBERNETES}/deb/ /" \
  > /etc/apt/sources.list.d/kubernetes.list
apt-get update -qq
apt-get install -y -qq kubelet kubeadm kubectl cri-tools >/dev/null
apt-mark hold kubelet kubeadm kubectl >/dev/null

echo "==> Configuring the node"
echo 'net.ipv4.ip_forward = 1' > /etc/sysctl.d/k8s.conf
sysctl -q -w net.ipv4.ip_forward=1 2>/dev/null || true
mkdir -p /etc/containerd
containerd config default | sed 's/SystemdCgroup = false/SystemdCgroup = true/' > /etc/containerd/config.toml
echo 'runtime-endpoint: unix:///run/containerd/containerd.sock' > /etc/crictl.yaml
systemctl enable containerd kubelet >/dev/null 2>&1
if [ -d /run/systemd/system ]; then systemctl restart containerd; fi

echo "==> Installing Helm ${HELM}"
arch="$(dpkg --print-architecture)"
curl -fsSL --retry 5 --retry-connrefused "https://get.helm.sh/helm-${HELM}-linux-${arch}.tar.gz" |
  tar -xz -C /usr/local/bin --strip-components=1 "linux-${arch}/helm"

echo "==> Loading practice repo (${PREP_REF})"
mkdir -p "$PREP_DIR"
git -C "$PREP_DIR" init -q
for attempt in 1 2 3 4 5; do
  if git -C "$PREP_DIR" fetch -q --depth 1 "$PREP_URL" "$PREP_REF"; then break; fi
  if [ "$attempt" = 5 ]; then exit 1; fi
  sleep $((attempt * 3))
done
git -C "$PREP_DIR" checkout -q --force FETCH_HEAD

cat > /root/.bashrc <<'RC'
PS1='\u@\h:\w# '
export KUBECONFIG=/etc/kubernetes/admin.conf
source /usr/share/bash-completion/bash_completion
source <(kubectl completion bash)
alias k=kubectl
complete -o default -F __start_kubectl k
RC
echo 'source /root/.bashrc' > /root/.profile
