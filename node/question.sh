#!/usr/bin/env bash
# One interface for both question sources. Runs as root in the control plane node.
#   1 to 19     CKA-PREP-2025-v2
#   101 to 132  cka-labs, where 101 is lab 01
# Usage: question.sh <start|check|topic> <no>
set -euo pipefail

PREP="/root/CKA-PREP-2025-v2"
LABS="/root/cka-labs"

prep() {
  case "$1" in
    start) "$PREP/scripts/run-question.sh" "$2" ;;
    check) "$PREP/scripts/validate-question.sh" "$2" ;;
    topic) basename "$PREP/Question-$2-"* | sed "s/^Question-$2-//; s/-/ /g" ;;
  esac
}

labs() {
  export CKA_ENV=kubeadm
  case "$1" in
    start) prepare "$2"; "$LABS/cka" start "$2" ;;
    check) "$LABS/cka" check "$2" ;;
    topic) sed -n 's/^TITLE="\(.*\)"$/\1/p' "$LABS/labs/$2-"*/meta ;;
  esac
}

# What some labs expect from the cluster before they start.
prepare() {
  case "$1" in
    32)
      # The kubelet keeps one dead container. When a pod crashes at once, "kubectl logs --previous"
      # often asks for the one before that, so the worker keeps two for this question.
      # https://kubernetes.io/docs/concepts/architecture/garbage-collection/#container-image-garbage-collection
      ssh node01 "echo KUBELET_EXTRA_ARGS=--maximum-dead-containers-per-container=2 > /etc/default/kubelet &&
        systemctl restart kubelet"
      ;;
  esac
  case "$1" in
    04)
      # The upgrade needs the package repository of the next minor version.
      # https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/change-package-repository/
      sed -i 's#/v1\.37/#/v1.38/#' /etc/apt/sources.list.d/kubernetes.list
      ;;
    11|32)
      "$LABS/cluster/addons.sh" metrics-server
      for _ in $(seq 1 60); do kubectl top nodes >/dev/null 2>&1 && break; sleep 2; done
      ;;
    13)
      # Needs two workers, so the control plane node becomes a normal one.
      kubectl label node controlplane node-role.kubernetes.io/control-plane-
      kubectl taint node controlplane node-role.kubernetes.io/control-plane- || true
      ;;
  esac
}

if [ "$2" -gt 100 ]; then labs "$1" "$(printf '%02d' $(($2 - 100)))"; else prep "$1" "$2"; fi
