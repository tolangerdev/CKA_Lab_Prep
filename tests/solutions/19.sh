# shellcheck shell=bash
kubectl -n relative-fawn set resources deployment/wordpress --containers=wordpress --requests=cpu=250m,memory=300Mi
kubectl -n relative-fawn rollout status deployment/wordpress --timeout=180s
