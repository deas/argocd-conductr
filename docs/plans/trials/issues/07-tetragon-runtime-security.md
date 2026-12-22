# 07 — Tetragon runtime security on the Hub

Status: ready-for-agent
Blocked by: none

**What to build:** Tetragon runs on the Hub as a Trial. It detects shells,
writes to sensitive files and privilege gain in the orders namespaces,
alerts through the Hub's Prometheus, and kills shells in `orders-test`. The
spike ends in a finding that says whether Tetragon should graduate.

The Hub has admission control and network visibility (Hubble),
but nothing watches what a process does once its pod runs. Tetragon was
chosen over Falco, KubeArmor and Tracee because it both detects and enforces
in the kernel, comes from the Cilium project the Hub already runs, and keeps
its policies in CRDs Argo CD can sync.

Out of scope: `kind-olm` and `vind-helm`, the Workload Cluster, Loki or any logs pipeline
(observability 06), namespaces other than `orders-test` and `orders-prod`,
Override (making a syscall fail instead of killing), a `make` demo target
and a Ginkgo spec.

- [ ] Tetragon is an element of `appset-infra-helm.yaml` in `kind-helm`
      only, with a pinned current chart version, deployed on every cold
      rebuild. Its values live in `apps/infra/tetragon`.
- [ ] Prometheus scrapes Tetragon's metrics (`ServiceMonitor`). A
      `PrometheusRule` raises an alert when one of the policies below
      matches. A `GrafanaDashboard` CR shows the event counts by policy and
      namespace.
- [ ] A separate `tetragon-policies` app, a Kustomize `base/` +
      `envs/kind/` in `apps/infra/tetragon-policies`, is an element of
      `kind-helm`'s `appset-infra-misc.yaml` tracking `wip`, like `gatekeeper-library`.
      It holds only `TracingPolicyNamespaced` resources, so no policy
      reaches beyond its namespace.
- [ ] In `orders-test` and `orders-prod` the policies detect:
      - a shell or package manager starting (`sh`, `bash`, `apk`, `apt`, …);
      - a write to sensitive files (`/etc/passwd`, `/etc/shadow`,
        `/etc/sudoers`, cron);
      - privilege gain (`setuid` to root, new capabilities).
- [ ] In `orders-test` only, a starting shell is killed (`Sigkill`).
      `orders-prod` detects it and lets it run.
- [ ] `tools/validate.sh` passes for `kind-helm` and `kind-olm`
      (unchanged).
- [ ] After a cold Hub rebuild, Tetragon and `tetragon-policies` are
      Synced/Healthy and `make test` passes.
- [ ] `kubectl exec ... -- sh` in `orders-prod` shows an event in Tetragon's
      `export-stdout` log and an alert in Alertmanager.
- [ ] The same in `orders-test` kills the shell (exit 137) and raises the
      alert too.
- [ ] In `orders-prod`, a write to `/etc/passwd` and a privilege gain each
      show an event.
- [ ] One hour of normal running raises none of these alerts.
- [ ] Tetragon's CPU and memory use on the node is recorded.
- [ ] `docs/finding-tetragon-runtime-security.md` records what worked, the
      noise, the overhead, how widening to platform namespaces would go, and
      whether Tetragon should graduate to Core Component.
- [ ] README's "Trials on the hub" list names Tetragon.

## Comments

2026-12-22 — Decided with the human in a grilling session: detection first,
then one enforced policy; Tetragon only; a Trial deployed on every cold
rebuild; metrics and alerts, raw events via `kubectl logs`; shell, sensitive
files and privilege gain in the orders namespaces; Sigkill in `orders-test`
only; policies in a separate `tetragon-policies` app; done means the ticket's
results plus a finding document.
2026-12-22 — Narrowed with the human to `kind-helm` only, like Kyverno
(auth-security 02): a deliberate split from `kind-olm`. `vind-helm` is left
out too: it runs in vCluster on Docker, and Tetragon's eBPF there is
untested.
