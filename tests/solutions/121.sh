# shellcheck shell=bash
kubectl -n kube-system patch service kube-dns -p '{"spec":{"selector":{"k8s-app":"kube-dns"}}}'
# Adds the hosts plugin after the line "ready" of the Corefile.
kubectl -n kube-system get configmap coredns -o yaml |
  sed 's/^\( *\)ready$/&\n\1hosts {\n\1   10.10.10.10 legacy.cka.internal\n\1   fallthrough\n\1}/' |
  kubectl replace -f -
kubectl -n kube-system rollout restart deployment coredns
kubectl -n kube-system rollout status deployment coredns --timeout=120s
kubectl -n kube-system get service kube-dns -o jsonpath='{.spec.clusterIP}' > "$W/dns-ip.txt"
echo "web.cka-21.svc.$(state CLUSTER_DOMAIN)" > "$W/fqdn.txt"
