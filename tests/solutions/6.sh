# shellcheck shell=bash
kubectl get crd | grep cert-manager > /root/resources.yaml
# The API server needs a moment to publish the documentation of new CRDs.
for _ in $(seq 1 30); do
  kubectl explain certificate.spec.subject > /root/subject.yaml && break
  sleep 2
done
