# Ubuntu machine with systemd for the Docker variant of the lab.
FROM ubuntu:26.04

ENV container=docker
RUN apt-get update -qq \
  && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends systemd systemd-sysv dbus >/dev/null \
  && systemctl mask getty.target console-getty.service systemd-udevd.service systemd-networkd.service systemd-resolved.service

ARG PREP_REF
COPY --chmod=0755 provision.sh /opt/cka-lab/
RUN /opt/cka-lab/provision.sh && rm -rf /var/lib/apt/lists/*
COPY --chmod=0755 cluster.sh question.sh entrypoint.sh /opt/cka-lab/

WORKDIR /root
# Tells systemd to shut down cleanly.
STOPSIGNAL SIGRTMIN+3
ENTRYPOINT ["/opt/cka-lab/entrypoint.sh"]
