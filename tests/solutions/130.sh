# shellcheck shell=bash
ssh node01 'sed -i "s#clientCAFile: .*#clientCAFile: /etc/kubernetes/pki/ca.crt#" /var/lib/kubelet/config.yaml &&
  systemctl enable kubelet && systemctl restart kubelet'
kubectl wait --for=condition=Ready node/node01 --timeout=120s
