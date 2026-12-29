#!/usr/bin/env bash
# Turns a plain Ubuntu machine into a Kubernetes node. Runs as root, both in the
# Docker image build and in the Multipass VMs.
# Follows https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/
set -euo pipefail

KUBERNETES="${KUBERNETES:-v1.37}"
HELM="${HELM:-v3.22.2}"
# Pinned commits of the question sources, so their scripts cannot change unnoticed.
PREP_REF="${PREP_REF:-fae0c1b6f889400ac9f1e69104f21182b639a9fe}"
LABS_REF="10fddc0fb437eec0e58363ac5aa7d981a3760a04"

export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq --no-install-recommends \
  bash-completion ca-certificates conntrack containerd curl ethtool git gpg iproute2 \
  iptables iputils-ping jq kmod less openssh-client openssh-server openssl procps python3 socat sudo vim wget >/dev/null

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

# Usage: load_questions <GitHub repo> <commit>
load_questions() {
  local dir="/root/${1#*/}" attempt
  echo "==> Loading questions from $1 ($2)"
  mkdir -p "$dir"
  git -C "$dir" init -q
  for attempt in 1 2 3 4 5; do
    if git -C "$dir" fetch -q --depth 1 "https://github.com/$1.git" "$2"; then break; fi
    if [ "$attempt" = 5 ]; then exit 1; fi
    sleep $((attempt * 3))
  done
  git -C "$dir" checkout -q --force FETCH_HEAD
}
load_questions markdjones82/CKA-PREP-2025-v2 "$PREP_REF"
load_questions adilansari488/cka-labs "$LABS_REF"

# Bugs in this version of cka-labs, fixed in the local copy:
# All labs: pods need the default service account, which appears shortly after the namespace.
# shellcheck disable=SC2016
sed -i '/kubectl create ns "$ns"/a\    kubectl -n "$ns" wait --for=create serviceaccount/default --timeout=60s >/dev/null' /root/cka-labs/lib/common.sh
# Lab 12: the helper "check" has its own variable "rc", so the CPU request is always seen as empty.
sed -i 's/\brc\b/req_cpu/g' /root/cka-labs/labs/12-*/check.sh
# Labs 18 and 19: the description is longer than the 64 characters that Kubernetes allows.
sed -i '/description: "CKA lab placeholder/d' /root/cka-labs/labs/1[89]-*/setup.sh

cat > /root/.bashrc <<'RC'
PS1='\u@\h:\w# '
export KUBECONFIG=/etc/kubernetes/admin.conf
source /usr/share/bash-completion/bash_completion
source <(kubectl completion bash)
alias k=kubectl
complete -o default -F __start_kubectl k
RC
echo 'source /root/.bashrc' > /root/.profile
