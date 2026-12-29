# shellcheck shell=bash
kubectl get crd -o custom-columns=NAME:.metadata.name,GROUP:.spec.group --no-headers |
  awk '$2 == "cka07.example.com" {print $1}' > "$W/crds.txt"
kubectl explain widgets.spec.size > "$W/size-doc.txt"
max="$(kubectl get crd widgets.cka07.example.com \
  -o jsonpath='{.spec.versions[0].schema.openAPIV3Schema.properties.spec.properties.size.maximum}')"
kubectl apply -f - <<YAML
apiVersion: cka07.example.com/v1
kind: Widget
metadata: {name: big, namespace: cka-07}
spec: {size: $max}
---
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata: {name: gadgets.cka07.example.com}
spec:
  group: cka07.example.com
  scope: Namespaced
  names: {kind: Gadget, plural: gadgets, singular: gadget, shortNames: [gd]}
  versions:
  - name: v1
    served: true
    storage: true
    additionalPrinterColumns:
    - {name: Color, type: string, jsonPath: .spec.color}
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            properties:
              color: {type: string, enum: [red, blue]}
YAML
kubectl wait --for=condition=Established crd/gadgets.cka07.example.com
# The API server needs a moment to serve a new CRD.
for _ in $(seq 1 30); do
  kubectl apply -f - <<'YAML' && break
apiVersion: cka07.example.com/v1
kind: Gadget
metadata: {name: g1, namespace: cka-07}
spec: {color: blue}
YAML
  sleep 2
done
