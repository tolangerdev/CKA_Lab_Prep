# shellcheck shell=bash
kubectl -n echo-sound expose deployment echo --name echo-service --type NodePort --port 8080 --target-port 8080
kubectl -n echo-sound create ingress echo --rule="example.org/echo*=echo-service:8080"
kubectl -n echo-sound rollout status deployment/echo --timeout=120s
port="$(kubectl -n echo-sound get service echo-service -o jsonpath='{.spec.ports[0].nodePort}')"
curl -fsS --retry 5 --retry-connrefused -o /dev/null "http://node01:$port/echo"
