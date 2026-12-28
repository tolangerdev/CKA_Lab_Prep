# shellcheck shell=bash
helm repo add argocd https://argoproj.github.io/argo-helm
kubectl create namespace argocd
helm template argocd argocd/argo-cd --version 7.7.3 -n argocd --set crds.install=false > /root/argo-helm.yaml
