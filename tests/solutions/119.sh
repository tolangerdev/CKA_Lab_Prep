# shellcheck shell=bash
kubectl -n cka-19 apply -f - <<YAML
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: shop-gw}
spec:
  gatewayClassName: $(state GWCLASS)
  listeners:
  - {name: http, protocol: HTTP, port: 80, hostname: shop.cka.local}
  - name: https
    protocol: HTTPS
    port: 443
    hostname: shop.cka.local
    tls: {mode: Terminate, certificateRefs: [{name: shop-tls}]}
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: shop-route}
spec:
  parentRefs: [{name: shop-gw, sectionName: https}]
  hostnames: [shop.cka.local]
  rules:
  - matches: [{path: {type: PathPrefix, value: /cart}}]
    backendRefs: [{name: cart, port: 80}]
  - matches: [{path: {type: PathPrefix, value: /}}]
    backendRefs: [{name: web, port: 80}]
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: shop-redirect}
spec:
  parentRefs: [{name: shop-gw, sectionName: http}]
  hostnames: [shop.cka.local]
  rules:
  - filters:
    - type: RequestRedirect
      requestRedirect: {scheme: https, statusCode: 301}
YAML
kubectl -n cka-19 delete ingress shop
