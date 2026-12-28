# CKA Lab Prep

A local practice environment for the CKA exam (Certified Kubernetes Administrator) on your own Mac.
One command starts a Kubernetes cluster and loads the questions from
[CKA-PREP-2025-v2](https://github.com/markdjones82/CKA-PREP-2025-v2) into it.

## Overview for product owners

| Question | Answer |
|---|---|
| What is it for? | Hands-on Kubernetes administration practice without touching real systems |
| What happens? | The lab sets up a question, you solve it, and a script validates the result |
| Cost? | No cloud costs. Docker Desktop may require a paid licence in larger companies |
| Risk? | Low: everything runs in a separate cluster that `./lab down` removes |
| Limits? | 17 of 19 questions are supported, see [Questions](#questions) |

## Installation

Requirements: [Docker Desktop](https://docs.docker.com/desktop/setup/install/mac-install/) and
[Homebrew](https://brew.sh). As a rule of thumb, give Docker 4 CPUs and 6 to 8 GB of RAM.

```bash
brew install kind
```

## Usage

```bash
./lab up          # create the cluster and load the questions
./lab start 15    # set up question 15, the task is printed at the end
./lab shell       # terminal in the control plane node, solve it here ("exit" to leave)
./lab check 15    # validate your solution
```

| Command | Effect |
|---|---|
| `./lab status` | Show nodes and pods |
| `./lab reset` | Delete and recreate the cluster, recommended before each new question |
| `./lab down` | Delete the cluster |

`./lab shell` provides `kubectl`, the short form `k`, tab completion, `vim` and `sudo`.
Sample solutions are in `~/CKA-PREP-2025-v2/Question-*/SolutionNotes.bash` inside the node.

## Questions

| No. | Topic | Note |
|---|---|---|
| 1 | MariaDB, PersistentVolume | |
| 2 | Argo CD with Helm | Helm is installed when you start the question |
| 3 | Sidecar | |
| 4, 19 | Resource allocation | kind nodes report the resources of the Docker VM |
| 5 | HPA | |
| 6 | CRDs (cert-manager) | |
| 7 | PriorityClass | |
| 8 | Install a CNI | **not in kind**: expects Cilium and SSH to `node01` |
| 9 | cri-dockerd | **not in kind**: needs a VM and an amd64 package |
| 10 | Taints and tolerations | `node01` is called `cka-lab-worker` here |
| 11 | Gateway API | |
| 12 | Ingress | No ingress controller, test through the NodePort inside the node |
| 13 | NetworkPolicy | |
| 14 | StorageClass | |
| 15 | Fix the etcd port | |
| 16 | NodePort | |
| 17 | TLS configuration | |
| 18 | `kubectl patch` | |

**Test status:** setup and validation with a correct solution are tested for 1, 2, 10, 14, 15 and 16
(on Linux). For 5, only the HPA validation is tested, not metrics-server. For 6, the setup is tested,
but not that cert-manager starts. For the remaining questions, only the setup is tested.

For 8 and 9, use the [Killercoda playground](https://killercoda.com/playgrounds/scenario/cka).

## How it works

```text
Mac ── ./lab ── Docker Desktop
                 ├── cka-lab-control-plane   API server, etcd, practice repo
                 └── cka-lab-worker          workloads
```

The scripts of the practice repo expect Linux and root permissions. They therefore run in the
control plane node and not on the Mac.

The lab loads a **pinned commit** of the practice repo, so that changes by others are never run
unnoticed. To try a different version:

```bash
CKA_PREP_REF=custom-main ./lab reset
```

The practice repo has no licence file. Its content is therefore only downloaded, not stored here.

## Troubleshooting

| Problem | Solution |
|---|---|
| `Docker is not running` | Start Docker Desktop |
| `./lab up` fails | Run it again, it continues where it stopped. If that does not help: `./lab reset` |
| `connection refused` in question 15 | Part of the task. After your fix, wait 1 to 2 minutes |
| A question behaves strangely | `./lab reset`, leftovers of earlier questions interfere |

## Tests

```bash
./tests/smoke.sh
```

The test solves question 15 automatically. It **deletes the cluster `cka-lab`**. GitHub Actions runs
it together with `shellcheck` on every push to `main` and on pull requests.

## Official documentation

- [kind: Quick Start](https://kind.sigs.k8s.io/docs/user/quick-start/) and [configuration](https://kind.sigs.k8s.io/docs/user/configuration/)
- [Kubernetes: Static Pods](https://kubernetes.io/docs/tasks/configure-pod-container/static-pod/)
- [Kubernetes: Operating etcd clusters](https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/)
- [CKA curriculum](https://github.com/cncf/curriculum)
