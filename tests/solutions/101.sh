# shellcheck shell=bash
cd "$W" || exit
kubectl apply -f - <<YAML
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata: {name: jane}
spec:
  request: $(base64 -w0 jane.csr)
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 86400
  usages: [client auth]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: {name: pod-reader, namespace: cka-01}
rules:
- {apiGroups: [""], resources: [pods], verbs: [get, list, watch]}
- {apiGroups: [""], resources: [pods/log], verbs: [get]}
YAML
kubectl -n cka-01 create rolebinding jane-pod-reader --role=pod-reader --user=jane
kubectl certificate approve jane
until [ -s jane.crt ]; do
  sleep 1
  kubectl get csr jane -o jsonpath='{.status.certificate}' | base64 -d > jane.crt
done
server="$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')"
export KUBECONFIG="$W/jane.kubeconfig"
kubectl config set-cluster kubernetes --server="$server" --certificate-authority=/etc/kubernetes/pki/ca.crt --embed-certs
kubectl config set-credentials jane --client-key=jane.key --client-certificate=jane.crt --embed-certs
kubectl config set-context jane@cka --cluster=kubernetes --user=jane --namespace=cka-01
kubectl config use-context jane@cka
