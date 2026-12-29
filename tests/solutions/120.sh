# shellcheck shell=bash
kubectl -n cka-20 create secret tls app-tls --cert="$W/apps.crt" --key="$W/apps.key"
kubectl -n cka-20 create ingress apps --class="$(state INGRESSCLASS)" --default-backend=app1:80 \
  --annotation=nginx.ingress.kubernetes.io/rewrite-target=/ \
  --rule="apps.cka.local/app1*=app1:80,tls=app-tls" --rule="apps.cka.local/app2=app2:80"
