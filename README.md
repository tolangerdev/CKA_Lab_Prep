# CKA-Lab lokal

Übungsumgebung für die CKA-Prüfung (Certified Kubernetes Administrator) auf dem eigenen Mac.
Ein Befehl startet einen Kubernetes-Cluster und lädt die Aufgaben aus
[CKA-PREP-2025-v2](https://github.com/markdjones82/CKA-PREP-2025-v2) hinein.

## Überblick für Product Owner

| Frage | Antwort |
|---|---|
| Wozu? | Kubernetes-Administration praktisch üben, ohne echte Systeme zu gefährden |
| Was passiert? | Das Lab richtet eine Aufgabe ein, man löst sie, ein Skript prüft das Ergebnis |
| Kosten? | Keine Cloud-Kosten. Docker Desktop kann in größeren Firmen lizenzpflichtig sein |
| Risiko? | Gering: Alles läuft in einem eigenen Cluster und ist mit `./lab down` wieder weg |
| Grenzen? | 17 von 19 Aufgaben sind vorgesehen, Details siehe [Aufgaben](#aufgaben) |

## Installation

Voraussetzungen: [Docker Desktop](https://docs.docker.com/desktop/setup/install/mac-install/) und
[Homebrew](https://brew.sh). Docker am besten 4 CPUs und 6 bis 8 GB RAM geben (Richtwert).

```bash
brew install kind
```

## Benutzung

```bash
./lab up          # Cluster erstellen und Aufgaben laden
./lab start 15    # Aufgabe 15 einrichten, der Aufgabentext erscheint am Ende
./lab shell       # Terminal im Control-Plane-Node, hier wird gelöst ("exit" beendet)
./lab check 15    # Lösung prüfen
```

| Befehl | Wirkung |
|---|---|
| `./lab status` | Nodes und Pods anzeigen |
| `./lab reset` | Cluster löschen und neu erstellen, empfohlen vor jeder neuen Aufgabe |
| `./lab down` | Cluster löschen |

In `./lab shell` funktionieren `kubectl`, die Kurzform `k`, Tab-Vervollständigung, `vim` und `sudo`.
Musterlösungen liegen dort unter `~/CKA-PREP-2025-v2/Question-*/SolutionNotes.bash`.

## Aufgaben

| Nr. | Thema | Hinweis |
|---|---|---|
| 1 | MariaDB, PersistentVolume | |
| 2 | Argo CD mit Helm | Helm wird beim Start installiert |
| 3 | Sidecar | |
| 4, 19 | Ressourcen aufteilen | kind-Nodes melden die Ressourcen der Docker-VM |
| 5 | HPA | |
| 6 | CRDs (cert-manager) | |
| 7 | PriorityClass | |
| 8 | CNI installieren | **nicht in kind**: erwartet Cilium und SSH zu `node01` |
| 9 | cri-dockerd | **nicht in kind**: braucht eine VM und ein amd64-Paket |
| 10 | Taints und Tolerations | `node01` heißt hier `cka-lab-worker` |
| 11 | Gateway API | |
| 12 | Ingress | Ohne Ingress-Controller, Test über den NodePort im Node |
| 13 | NetworkPolicy | |
| 14 | StorageClass | |
| 15 | etcd-Port reparieren | |
| 16 | NodePort | |
| 17 | TLS-Konfiguration | |
| 18 | `kubectl patch` | |

**Teststand:** Einrichtung und Prüfung mit richtiger Lösung sind für 1, 2, 10, 14, 15 und 16 getestet
(unter Linux). Bei 5 ist nur die HPA-Prüfung getestet, nicht der metrics-server. Bei 6 ist die Einrichtung
getestet, nicht der Start von cert-manager. Bei den übrigen Aufgaben ist nur die Einrichtung getestet.

Für 8 und 9 eignet sich der [Killercoda-Playground](https://killercoda.com/playgrounds/scenario/cka).

## Wie es funktioniert

```text
Mac ── ./lab ── Docker Desktop
                 ├── cka-lab-control-plane   API-Server, etcd, Übungs-Repo
                 └── cka-lab-worker          Anwendungen
```

Die Skripte des Übungs-Repos erwarten Linux und Root-Rechte. Deshalb laufen sie im
Control-Plane-Node und nicht auf dem Mac.

Geladen wird ein **fester Stand** (Commit) des Übungs-Repos, damit fremde Änderungen nicht
unbemerkt ausgeführt werden. Einen anderen Stand testen:

```bash
CKA_PREP_REF=custom-main ./lab reset
```

Das Übungs-Repo enthält keine Lizenzdatei. Sein Inhalt wird darum nur geladen und nicht hier abgelegt.

## Fehlerbehebung

| Problem | Lösung |
|---|---|
| `Docker läuft nicht` | Docker Desktop starten |
| Abbruch bei `./lab up` | Befehl wiederholen, er setzt an der fehlenden Stelle an. Hilft das nicht: `./lab reset` |
| `connection refused` bei Aufgabe 15 | Gehört zur Aufgabe. Nach der Lösung 1 bis 2 Minuten warten |
| Aufgabe verhält sich seltsam | `./lab reset`, Reste früherer Aufgaben stören |

## Tests

```bash
./tests/smoke.sh
```

Der Test löst Aufgabe 15 automatisch. Er **löscht dabei den Cluster `cka-lab`**. In GitHub Actions
läuft er bei jedem Push auf `main` und bei Pull Requests, zusammen mit `shellcheck`.

## Offizielle Dokumentation

- [kind: Quick Start](https://kind.sigs.k8s.io/docs/user/quick-start/) und [Konfiguration](https://kind.sigs.k8s.io/docs/user/configuration/)
- [Kubernetes: Static Pods](https://kubernetes.io/docs/tasks/configure-pod-container/static-pod/)
- [Kubernetes: etcd betreiben](https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/)
- [CKA-Prüfungsinhalte](https://github.com/cncf/curriculum)
