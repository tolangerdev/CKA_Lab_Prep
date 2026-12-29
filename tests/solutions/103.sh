# shellcheck shell=bash
# https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/
manifests=/etc/kubernetes/manifests
pki=/etc/kubernetes/pki/etcd
etcdctl --endpoints=https://127.0.0.1:2379 --cacert=$pki/ca.crt --cert=$pki/server.crt --key=$pki/server.key \
  snapshot save /opt/cka-03/etcd-backup.db
mv $manifests/kube-apiserver.yaml /root/
etcdutl snapshot restore /opt/cka-03/provided-snapshot.db --data-dir /var/lib/etcd-restore
sed -i 's#path: /var/lib/etcd$#path: /var/lib/etcd-restore#' $manifests/etcd.yaml
for _ in $(seq 1 90); do
  id="$(crictl ps --name '^etcd$' --state running -q)"
  if [ -n "$id" ] && crictl inspect "$id" | grep etcd-restore >/dev/null; then break; fi
  sleep 2
done
mv /root/kube-apiserver.yaml $manifests/
for _ in $(seq 1 90); do kubectl get --raw=/readyz >/dev/null 2>&1 && break; sleep 2; done
