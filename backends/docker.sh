# shellcheck shell=bash
# Docker variant: the nodes are Ubuntu containers. Sourced by ./lab.

IMAGE="cka-lab-node"
SNAPSHOT="cka-lab-snapshot"
NETWORK="cka-lab"
# Fixed addresses, so the cluster survives a restart. Only visible inside Docker.
SUBNET="172.29.77.0/24"
CP_IP="172.29.77.10"
WORKER_IP="172.29.77.11"

backend_check() {
  command -v docker >/dev/null 2>&1 || die "'docker' is missing. Install Docker Desktop."
  docker info >/dev/null 2>&1 || die "Docker is not running. Start Docker Desktop."
}

node_run() { docker exec "$@"; }

node_terminal() { docker exec -it -w /root "$1" bash -l; }

cp_address() { echo "$CP_IP"; }

nodes_exist() { docker container inspect "$CP" "$WORKER" >/dev/null 2>&1; }

nodes_start() { docker start "$CP" "$WORKER" >/dev/null; }

nodes_create() {
  docker build -t "$IMAGE" ${CKA_PREP_REF:+--build-arg "PREP_REF=$CKA_PREP_REF"} "$ROOT/node"
  docker network inspect "$NETWORK" >/dev/null 2>&1 ||
    docker network create --subnet "$SUBNET" "$NETWORK" >/dev/null
  run_container "$CP" controlplane "$CP_IP" "$IMAGE"
  run_container "$WORKER" node01 "$WORKER_IP" "$IMAGE"
}

# Kubernetes nodes need --privileged. No ports and no personal folders are shared.
run_container() {
  docker run -d --privileged --cgroupns=private --name "$1" --hostname "$2" \
    --network "$NETWORK" --ip "$3" \
    --add-host "controlplane:$CP_IP" --add-host "node01:$WORKER_IP" \
    --tmpfs /run --tmpfs /tmp -v "$1:/var" -v /lib/modules:/lib/modules:ro "$4" >/dev/null
  wait_for_systemd "$1"
  docker run --rm --entrypoint cat "$IMAGE" /etc/resolv.conf |
    docker exec -i "$1" tee /etc/kubelet-resolv.conf >/dev/null
}

wait_for_systemd() {
  for _ in $(seq 1 60); do
    docker exec "$1" systemctl is-active -q containerd 2>/dev/null && return 0
    sleep 1
  done
  docker logs --tail 30 "$1" >&2
  die "The Ubuntu container $1 did not start (log above)."
}

copy_volume() {
  docker run --rm --privileged --entrypoint cp -v "$1:/from:ro" -v "$2:/to" "$IMAGE" -a /from/. /to/
}

snapshot_save() {
  local node
  docker stop -t 30 "$CP" "$WORKER" >/dev/null
  for node in "$CP" "$WORKER"; do
    docker commit "$node" "$SNAPSHOT:$node" >/dev/null
    copy_volume "$node" "$node-snapshot"
  done
  nodes_start
}

snapshot_exists() {
  docker image inspect "$SNAPSHOT:$CP" "$SNAPSHOT:$WORKER" >/dev/null 2>&1 &&
    docker volume inspect "$CP-snapshot" "$WORKER-snapshot" >/dev/null 2>&1
}

snapshot_restore() {
  local node
  docker rm -f "$CP" "$WORKER" >/dev/null
  for node in "$CP" "$WORKER"; do
    docker volume rm "$node" >/dev/null
    copy_volume "$node-snapshot" "$node"
  done
  run_container "$CP" controlplane "$CP_IP" "$SNAPSHOT:$CP"
  run_container "$WORKER" node01 "$WORKER_IP" "$SNAPSHOT:$WORKER"
}

nodes_delete() {
  docker rm -f "$CP" "$WORKER" >/dev/null 2>&1 || true
  docker volume rm "$CP" "$WORKER" "$CP-snapshot" "$WORKER-snapshot" >/dev/null 2>&1 || true
  docker image rm "$SNAPSHOT:$CP" "$SNAPSHOT:$WORKER" "$IMAGE" >/dev/null 2>&1 || true
  docker network rm "$NETWORK" >/dev/null 2>&1 || true
}
