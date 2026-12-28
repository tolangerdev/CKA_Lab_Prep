# shellcheck shell=bash
kubectl -n nginx-static get configmap nginx-config -o yaml | sed 's/TLSv1\.2 //g' | kubectl apply -f -
echo "$(kubectl -n nginx-static get service nginx-static -o jsonpath='{.spec.clusterIP}') ckaquestion.k8s.local" >> /etc/hosts
kubectl -n nginx-static rollout restart deployment/nginx-static
kubectl -n nginx-static rollout status deployment/nginx-static --timeout=120s
curl -fsSk --retry 5 --retry-connrefused --tlsv1.3 https://ckaquestion.k8s.local
