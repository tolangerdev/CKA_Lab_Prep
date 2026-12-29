# shellcheck shell=bash
kubectl -n cka-18 apply -f - <<YAML
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: web-gw}
spec:
  gatewayClassName: $(state GWCLASS)
  listeners:
  - {name: http, protocol: HTTP, port: 80}
  - name: https
    protocol: HTTPS
    port: 443
    hostname: web.cka.local
    tls: {mode: Terminate, certificateRefs: [{name: web-tls}]}
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: web-route}
spec:
  parentRefs: [{name: web-gw}]
  hostnames: [web.cka.local]
  rules:
  - matches: [{path: {type: PathPrefix, value: /api}}]
    backendRefs: [{name: api, port: 80}]
  - matches: [{path: {type: PathPrefix, value: /}}]
    backendRefs: [{name: web, port: 80}]
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: canary}
spec:
  parentRefs: [{name: web-gw}]
  hostnames: [web.cka.local]
  rules:
  - matches: [{headers: [{type: Exact, name: x-canary, value: "true"}]}]
    backendRefs:
    - {name: web, port: 80, weight: 80}
    - {name: api, port: 80, weight: 20}
YAML
