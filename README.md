# CKA Lab Prep

A local practice environment for the CKA exam (Certified Kubernetes Administrator) on your own Mac.
One command starts a Linux container with its own Kubernetes cluster and loads the questions from
[CKA-PREP-2025-v2](https://github.com/markdjones82/CKA-PREP-2025-v2) into it. The Mac only needs Docker.

## Overview for product owners

| Question | Answer |
|---|---|
| What is it for? | Hands-on Kubernetes administration practice without touching real systems |
| What happens? | The lab sets up a question, you solve it, and a script validates the result |
| Cost? | No cloud costs. Docker Desktop may require a paid licence in larger companies |
| Risk? | Low: everything runs in one separate container that `./lab down` removes, see [Isolation](#isolation) |
| Limits? | 17 of 19 questions are supported, see [Questions](#questions) |

## Installation

The only requirement is [Docker Desktop](https://docs.docker.com/desktop/setup/install/mac-install/).
As a rule of thumb, give Docker 4 CPUs and 6 to 8 GB of RAM.

```bash
git clone https://github.com/tolangerdev/CKA_Lab_Prep.git
cd CKA_Lab_Prep
```

## Usage

```bash
./lab up          # build the lab container, create the cluster, load the questions
./lab play        # play with random questions
```

A round works like this:

1. The lab offers a random question that you have not solved yet. Accept with `y` or stop with `n`.
2. A terminal opens in the control plane node. Solve the question there, then type `exit`.
3. Your solution is validated automatically. If it is not correct yet, you can go back and try again.
4. The lab shows your score and offers the next question. Each further question gets a fresh cluster,
   which takes about a minute.

The score is kept until you run `./lab down`.

| Command | Effect |
|---|---|
| `./lab start 15` | Play, but begin with question 15 |
| `./lab check 15` | Validate a question again |
| `./lab node` | Reopen the terminal in the control plane node |
| `./lab shell` | Log in to the Linux container, with `kubectl`, `kind` and `docker` |
| `./lab status` | Show nodes and pods |
| `./lab reset` | Delete and recreate the cluster, recommended before `./lab start` |
| `./lab down` | Delete the container with everything in it, including downloaded images |

No SSH is needed, the lab takes you straight into the node. There you have `kubectl`, the
short form `k`, tab completion, `vim` and `sudo`.
Sample solutions are in `~/CKA-PREP-2025-v2/Question-*/SolutionNotes.bash` inside the node.

Inside the Linux container the same commands work without `./`, for example `lab start 15`.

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
Mac (Docker Desktop)
 └── cka-lab                      Linux container with Docker, kind and kubectl
      ├── cka-lab-control-plane   API server, etcd, practice repo
      └── cka-lab-worker          workloads
```

The scripts of the practice repo expect Linux and root permissions. They therefore run in the
control plane node.

| File | Purpose |
|---|---|
| `lab` | Runs on the Mac, starts the container and passes commands on |
| `image/Dockerfile` | The Linux container, based on the official `docker:dind` image |
| `image/lab` | Runs in the container, manages the cluster and the questions |
| `image/kind-config.yaml` | One control plane node and one worker |

### Isolation

The cluster has its own Docker inside the container. It does not appear in the `kubectl`
configuration of the Mac, and the lab shares no folders and opens no ports on the Mac.
Docker-in-Docker requires `--privileged`. This separates the lab from your other containers and
clusters, but it is **not a hard security boundary** like a virtual machine of its own.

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
| The Mac was restarted | `./lab up` starts the existing lab again |
| Changes to `image/` have no effect | `./lab down`, then `./lab up` |
| A question behaves strangely | `./lab reset`, leftovers of earlier questions interfere |

## Tests

```bash
./tests/smoke.sh
```

The test restarts and resets the lab, solves question 15 and plays a round of the game. It **deletes an existing lab**.
GitHub Actions runs it together with `shellcheck` on every push.

## Official documentation

- [Docker official image, including Docker-in-Docker](https://hub.docker.com/_/docker)
- [kind: Quick Start](https://kind.sigs.k8s.io/docs/user/quick-start/) and [configuration](https://kind.sigs.k8s.io/docs/user/configuration/)
- [Kubernetes: Static Pods](https://kubernetes.io/docs/tasks/configure-pod-container/static-pod/)
- [Kubernetes: Operating etcd clusters](https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/)
- [CKA curriculum](https://github.com/cncf/curriculum)
