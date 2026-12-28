#!/bin/bash
# Starts systemd in the Docker variant. Calico and kubelet need shared mounts.
set -e
mount --make-rshared /
exec /sbin/init
