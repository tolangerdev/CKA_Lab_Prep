# shellcheck shell=bash
# Multipass variant: the nodes are small Ubuntu VMs. Sourced by ./lab.
# https://documentation.ubuntu.com/multipass/

backend_check() {
  command -v multipass >/dev/null 2>&1 || die "'multipass' is missing. Install it with: brew install --cask multipass"
}

node_run() {
  local node="$1"
  shift
  multipass exec "$node" -- sudo "$@" </dev/null
}

node_terminal() { multipass exec "$1" -- sudo -i; }

cp_address() { node_run "$CP" hostname -I | awk '{print $1}'; }

nodes_exist() { multipass info "$CP" "$WORKER" >/dev/null 2>&1; }

nodes_start() { multipass start "$CP" "$WORKER"; }

nodes_create() {
  local zone=()
  # Newer versions spread VMs over zones. Both nodes have to share one network.
  if multipass help launch | grep -q -- --zone; then zone=(--zone zone1); fi
  launch "$CP" controlplane 2 2G ${zone[@]+"${zone[@]}"}
  launch "$WORKER" node01 2 2G ${zone[@]+"${zone[@]}"}
}

launch() {
  local vm="$1" name="$2" cpus="$3" memory="$4" file
  shift 4
  multipass launch 26.04 --name "$vm" --cpus "$cpus" --memory "$memory" --disk 15G --timeout 900 "$@"
  node_run "$vm" hostnamectl set-hostname "$name"
  for file in provision.sh cluster.sh question.sh; do
    multipass transfer - "$vm:$file" < "$ROOT/node/$file"
    node_run "$vm" install -D -m 0755 "/home/ubuntu/$file" "/opt/cka-lab/$file"
  done
  node_run "$vm" env ${CKA_PREP_REF:+"PREP_REF=$CKA_PREP_REF"} /opt/cka-lab/provision.sh
}

# Not available with the Apple Virtualization driver. "reset" then builds new VMs.
snapshot_save() {
  multipass stop "$CP" "$WORKER"
  if ! { multipass snapshot --name ready "$CP" && multipass snapshot --name ready "$WORKER"; }; then
    echo "Snapshots are not available, so './lab reset' will take several minutes."
  fi
  nodes_start
}

snapshot_exists() { multipass info "$CP.ready" "$WORKER.ready" >/dev/null 2>&1; }

snapshot_restore() {
  multipass stop --force "$CP" "$WORKER"
  multipass restore --destructive "$CP.ready"
  multipass restore --destructive "$WORKER.ready"
  nodes_start
}

nodes_delete() {
  multipass delete --purge "$CP" >/dev/null 2>&1 || true
  multipass delete --purge "$WORKER" >/dev/null 2>&1 || true
}
