# CKA Lab Prep

Practice for the CKA exam (Certified Kubernetes Administrator) on your own Mac, played like a game.
One command creates a real kubeadm cluster on two Ubuntu nodes and loads the questions from
[CKA-PREP-2025-v2](https://github.com/markdjones82/CKA-PREP-2025-v2) into it.

## Overview for product owners

| Question | Answer |
|---|---|
| What is it for? | Hands-on Kubernetes administration practice without touching real systems |
| What happens? | The lab offers a random question, you solve it, and your solution is validated automatically |
| Cost? | No cloud costs. Docker Desktop may require a paid licence in larger companies, Multipass is free |
| Risk? | Low: everything runs in separate nodes that `./lab down` removes, see [Isolation](#isolation) |
| Limits? | 17 of 19 questions are supported, see [Questions](#questions) |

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
Sample solutions are in `~/CKA-PREP-2025-v2/Question-*/SolutionNotes.bash` in the control plane node.

## Questions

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

**Test status:** GitHub Actions sets up, solves and validates all 17 questions in the Docker variant.
The Multipass variant is tested with question 15. All tests run on Linux, not on a Mac.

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
| `node/cluster.sh` | Creates the cluster with kubeadm, Calico and a default StorageClass |
| `node/Dockerfile` | Ubuntu image for the Docker variant |

After the setup, the lab saves a snapshot of the fresh cluster. A reset restores this snapshot
instead of building everything again.

The questions come from a **pinned commit**, so that changes by others are never run unnoticed.
To try a different version: `./lab down`, then `CKA_PREP_REF=custom-main ./lab up`.
The practice repo has no licence file. Its content is therefore only downloaded, not stored here.

### Isolation

The lab does not change the `kubectl` configuration of the Mac, opens no ports and shares no
personal folders. In the Docker variant, the nodes need `--privileged`. This separates them from
your other containers and clusters, but it is **not a hard security boundary**. The virtual machines
of the Multipass variant are separated more strongly.

## Troubleshooting

| Problem | Solution |
|---|---|
| `./lab up` was interrupted | Run it again, it starts over |
| `connection refused` in question 15 | Part of the task. After your fix, wait 1 to 2 minutes |
| The Mac was restarted | `./lab up` starts the existing lab again |
| The cluster does not come back | `./lab reset`. If that does not help: `./lab down`, then `./lab up` |
| `./lab reset` takes long with Multipass | Snapshots need the default `qemu` driver, see [Multipass drivers](https://documentation.ubuntu.com/multipass/latest/explanation/driver/) |

## Tests

```bash
./tests/smoke.sh docker      # or: multipass
```

The test creates the lab, restarts and resets it, solves question 15 and plays one more round.
`./tests/questions.sh` sets up, solves and validates all questions with `tests/solutions`. Both tests
**delete an existing lab**. GitHub Actions runs them on every push, together with `shellcheck`.

## Official documentation

- [Kubernetes: Installing kubeadm](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/)
- [Kubernetes: Creating a cluster with kubeadm](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/create-cluster-kubeadm/)
- [Kubernetes: Operating etcd clusters](https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/)
- [Calico: Overlay networking](https://docs.tigera.io/calico/latest/networking/configuring/vxlan-ipip)
- [Multipass](https://documentation.ubuntu.com/multipass/)
- [CKA curriculum](https://github.com/cncf/curriculum)

## License

The code in this repository is licensed under the [MIT License](LICENSE). This does not cover the
questions from [CKA-PREP-2025-v2](https://github.com/markdjones82/CKA-PREP-2025-v2), which are downloaded
during the setup and belong to their author.
