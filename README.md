# CKA Lab Prep

Practice for the CKA exam (Certified Kubernetes Administrator) on your own Mac, played like a game.
One command creates a real kubeadm cluster on two Ubuntu nodes and loads 49 questions into it. They
come from [CKA-PREP-2025-v2](https://github.com/markdjones82/CKA-PREP-2025-v2) and
[cka-labs](https://github.com/adilansari488/cka-labs).

## Overview for product owners

| Question | Answer |
|---|---|
| What is it for? | Hands-on Kubernetes administration practice without touching real systems |
| What happens? | The lab offers a random question, you solve it, and your solution is validated automatically |
| Cost? | No cloud costs. Docker Desktop may require a paid licence in larger companies, Multipass is free |
| Risk? | Low: everything runs in separate nodes that `./lab down` removes, see [Isolation](#isolation) |
| Limits? | 49 of 51 questions are supported, see [Questions](#questions) |

## Choose a variant

`./lab up` asks where the two Ubuntu nodes should run. The questions and commands are the same.

| | Docker | Multipass |
|---|---|---|
| Nodes are | Ubuntu containers | Ubuntu virtual machines with their own kernel |
| Best for | Everyday practice, quick resets | Conditions closest to the real exam |
| Install | [Docker Desktop](https://docs.docker.com/desktop/setup/install/mac-install/) | `brew install --cask multipass` |
| Memory | Give Docker Desktop 6 to 8 GB | The VMs use 4 GB |

You need only one of the two tools. Plan for about 15 GB of free disk space.

The colored menus come from [Gum](https://github.com/charmbracelet/gum). The lab downloads it into
its own folder on the first start, you do not have to install it. For plain text: `CKA_PLAIN=1 ./lab up`.

## Play

```bash
git clone https://github.com/tolangerdev/CKA_Lab_Prep.git
cd CKA_Lab_Prep
./lab up
```

The first start takes several minutes. Then the game begins:

1. The lab offers a random question that you have not solved yet. Accept with `y` or stop with `n`.
2. A terminal opens in the control plane node. Solve the question there, then type `exit`.
3. Your solution is validated automatically. If it is not correct yet, you can go back and try again.
4. The lab shows your score and offers the next question. Each further question gets a fresh cluster.

| Command | Effect |
|---|---|
| `./lab up` | Create or start the lab, then play. `./lab up docker` or `./lab up multipass` skips the choice |
| `./lab play` | Continue playing |
| `./lab start 15` | Play, but begin with question 15 |
| `./lab check 15` | Validate a question again |
| `./lab node` | Open a terminal in the control plane node, `./lab node node01` in the worker |
| `./lab status` | Show nodes and pods |
| `./lab reset` | Go back to a fresh cluster, recommended before `./lab start` |
| `./lab down` | Delete the lab and the score. Needed before you switch the variant |

The nodes provide `kubectl`, the short form `k`, tab completion, `helm`, `vim` and `sudo`.
From the control plane node, `ssh node01` opens the worker, as in the exam.

Sample solutions are available in the control plane node:

| Questions | Solution |
|---|---|
| 1 to 19 | `cat ~/CKA-PREP-2025-v2/Question-15*/SolutionNotes.bash` |
| 101 to 132 | `~/cka-labs/cka solution 30` for question 130. `~/cka-labs/cka task 30` shows the task again |

## Questions

### 1 to 19, from CKA-PREP-2025-v2

| No. | Topic | Note |
|---|---|---|
| 1 | MariaDB, PersistentVolume | |
| 2 | Argo CD with Helm | |
| 3 | Sidecar | |
| 4, 19 | Resource allocation | In Docker, nodes report the resources of the whole Docker VM |
| 5 | HPA | |
| 6 | CRDs (cert-manager) | |
| 7 | PriorityClass | |
| 8 | Install a CNI | **not supported**: expects a cluster with Cilium |
| 9 | cri-dockerd | **not supported**: the package does not run on Apple silicon |
| 10 | Taints and tolerations | |
| 11 | Gateway API | |
| 12 | Ingress | No ingress controller, test through the NodePort inside the node |
| 13 | NetworkPolicy | |
| 14 | StorageClass | |
| 15 | Fix the etcd port | |
| 16 | NodePort | |
| 17 | TLS configuration | |
| 18 | `kubectl patch` | |

For 8 and 9, use the [Killercoda playground](https://killercoda.com/playgrounds/scenario/cka).

### 101 to 132, from cka-labs

The number is the lab number of cka-labs plus 100.

| No. | Topic | Note |
|---|---|---|
| 101 | RBAC: user access with a certificate | |
| 102 | RBAC: ServiceAccount and ClusterRole | |
| 103 | etcd backup and restore | |
| 104 | Upgrade the control plane with kubeadm | From 1.37 to 1.38. In Docker, add `--ignore-preflight-errors=SystemVerification` to `kubeadm upgrade apply` |
| 105 | Helm: install, upgrade, rollback | |
| 106 | Kustomize | |
| 107 | Explore and write CRDs | |
| 108 | Static Pod on the worker | Write `name:` and `namespace:` on separate lines, the validation does not accept `{name: ...}` |
| 109 | Rolling update and rollback | |
| 110 | ConfigMaps and Secrets | |
| 111 | HPA | |
| 112 | ResourceQuota and LimitRange | |
| 113 | Taints and affinity | The control plane node also acts as a worker |
| 114 | PriorityClass | |
| 115 | Init container and sidecar | |
| 116 | Services and NodePort | |
| 117 | NetworkPolicy | |
| 118 | Gateway API | No controller, only the resources are validated |
| 119 | Migrate an Ingress to Gateway API | No controller, only the resources are validated |
| 120 | Ingress with TLS | No controller, only the resources are validated |
| 121 | Repair and extend CoreDNS | |
| 122 | Headless Service and StatefulSet | |
| 123 | Static PersistentVolume | |
| 124 | StorageClass and dynamic provisioning | |
| 125 | StatefulSet with volumes | |
| 126 | Troubleshoot: PVCs stay Pending | |
| 127 | Troubleshoot: CrashLoopBackOff | |
| 128 | Troubleshoot: Pods stay Pending | |
| 129 | Troubleshoot: Services without endpoints | |
| 130 | Troubleshoot: worker is NotReady | |
| 131 | Troubleshoot: broken scheduler | |
| 132 | Logs, metrics and events | |

### Test status

GitHub Actions sets up, solves and validates all 49 questions in the Docker variant. The Multipass
variant is tested with questions 15 and 130. All tests run on Linux, not on a Mac.

## How it works

```text
Mac
 └── Docker Desktop or Multipass
      ├── controlplane   Ubuntu with API server, etcd and the questions
      └── node01         Ubuntu worker for the workloads
```

| File | Purpose |
|---|---|
| `lab` | All commands and the game |
| `backends/docker.sh`, `backends/multipass.sh` | Create, start, snapshot and delete the nodes |
| `node/provision.sh` | Installs containerd, kubeadm, tools and the questions on Ubuntu |
| `node/question.sh` | Starts and validates a question from either source |
| `node/cluster.sh` | Creates the cluster with kubeadm, Calico and a default StorageClass |
| `node/Dockerfile` | Ubuntu image for the Docker variant |

After the setup, the lab saves a snapshot of the fresh cluster. A reset restores this snapshot
instead of building everything again.

The questions come from **pinned commits**, so that changes by others are never run unnoticed.
To try a different version of CKA-PREP-2025-v2: `./lab down`, then `CKA_PREP_REF=custom-main ./lab up`.
Both sources have no licence file. Their content is therefore only downloaded, not stored here.
`node/provision.sh` fixes three bugs in the downloaded copy of cka-labs: questions 112, 118 and 119
were impossible to solve, and the setup of a question failed now and then.

### Isolation

The lab does not change the `kubectl` configuration of the Mac, opens no ports and shares no
personal folders. In the Docker variant, the nodes need `--privileged`. This separates them from
your other containers and clusters, but it is **not a hard security boundary**. The virtual machines
of the Multipass variant are separated more strongly.

## Troubleshooting

| Problem | Solution |
|---|---|
| `This lab was created by an older version` | `./lab down`, then `./lab up`. This also deletes the score |
| `./lab up` was interrupted | Run it again, it starts over |
| `connection refused` in question 15 | Part of the task. After your fix, wait 1 to 2 minutes |
| The Mac was restarted | `./lab up` starts the existing lab again |
| The cluster does not come back | `./lab reset`. If that does not help: `./lab down`, then `./lab up` |
| `./lab reset` takes long with Multipass | Snapshots need the default `qemu` driver, see [Multipass drivers](https://documentation.ubuntu.com/multipass/latest/explanation/driver/) |

## Tests

```bash
./tests/smoke.sh docker      # or: multipass
```

The test creates the lab, restarts and resets it, plays the game with question 15 and solves
question 130. `./tests/questions.sh prep` sets up, solves and validates questions 1 to 19 with
`tests/solutions`, `./tests/questions.sh labs` does the same for 101 to 132. Both tests
**delete an existing lab**. GitHub Actions runs them together with `shellcheck` on every push, except for
changes to the documentation alone, and every Monday. GitHub pauses the weekly run after 60 days without
activity in the repository. You can enable it again in the Actions tab.

## Official documentation

- [Kubernetes: Installing kubeadm](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/)
- [Kubernetes: Creating a cluster with kubeadm](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/create-cluster-kubeadm/)
- [Kubernetes: Operating etcd clusters](https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/)
- [Calico: Overlay networking](https://docs.tigera.io/calico/latest/networking/configuring/vxlan-ipip)
- [Multipass](https://documentation.ubuntu.com/multipass/)
- [CKA curriculum](https://github.com/cncf/curriculum)

## License

The code in this repository is licensed under the [MIT License](LICENSE). This does not cover the
questions from [CKA-PREP-2025-v2](https://github.com/markdjones82/CKA-PREP-2025-v2) and
[cka-labs](https://github.com/adilansari488/cka-labs), which are downloaded during the setup and
belong to their authors.
