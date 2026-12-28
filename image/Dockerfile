# Linux machine for the lab: Docker-in-Docker plus kind, kubectl and Bash.
# Base image: https://hub.docker.com/_/docker
FROM docker:29-dind

# Set by Docker: arm64 on Apple silicon, amd64 on Intel.
ARG TARGETARCH
ARG KIND_VERSION=v0.33.0
# Same version as the default node image of this kind release.
ARG KUBECTL_VERSION=v1.37.0

RUN apk add --no-cache bash bash-completion curl git less vim

WORKDIR /tmp/downloads
RUN set -eux; \
    curl -fsSLO "https://github.com/kubernetes-sigs/kind/releases/download/${KIND_VERSION}/kind-linux-${TARGETARCH}"; \
    curl -fsSL "https://github.com/kubernetes-sigs/kind/releases/download/${KIND_VERSION}/kind-linux-${TARGETARCH}.sha256sum" | sha256sum -c -; \
    curl -fsSLO "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${TARGETARCH}/kubectl"; \
    echo "$(curl -fsSL "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${TARGETARCH}/kubectl.sha256")  kubectl" | sha256sum -c -; \
    install -m 0755 "kind-linux-${TARGETARCH}" /usr/local/bin/kind; \
    install -m 0755 kubectl /usr/local/bin/kubectl; \
    rm -rf /tmp/downloads

COPY kind-config.yaml /etc/cka-lab/kind-config.yaml
COPY --chmod=0755 lab /usr/local/bin/lab
COPY bashrc /root/.bashrc

WORKDIR /root
# An explicit socket keeps dockerd off the network (the image default also opens a TCP port).
CMD ["dockerd", "--host=unix:///var/run/docker.sock"]
