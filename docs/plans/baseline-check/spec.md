# Executable Baseline check

Status: ready-for-agent

## Problem Statement

The Hub has a **Baseline**: a fresh clone plus only the documented
out-of-git inputs (the sealed-secrets key) comes up with every Argo CD
Application Synced and Healthy and no alert firing except `Watchdog`, with no
accepted stragglers. Today the only way to check that is by hand: after
`make cluster-up` someone waits, lists the Applications, queries Prometheus
for firing alerts, and scans for stuck pods. During the 2026-12-20 settling
session that took a dozen manual snapshots across five rebuilds. Some missed
things: one snapshot was taken too early, another missed a transient alert
that a later one caught. Nothing stops the Baseline from quietly rotting again
("known stragglers", "mostly green"). The repo's only cluster test checks that
the Argo CD server Deployment has its replicas. It says nothing about whether
the platform as a whole is healthy.

## Solution

`make test`, run against a live Hub after `make cluster-up`, answers one
question: does this Hub meet the Baseline? It waits, within a bounded time,
for the Hub to settle, then passes or fails. A failure names exactly what is
wrong: which Applications are not Synced or not Healthy (and their state),
which alerts are firing, and which pods are stuck. The check knows the
Baseline's *definition*, not the Hub's component list. Adding a Core
Component, or bringing an Experiment back with a claimed Ticket, never
requires changing the check. The same check is what a future CI job runs on a
Hub built in GitHub Actions (`ci-testing` Ticket 01).

## User Stories

1. As a platform engineer, I want one command that tells me whether the Hub meets the Baseline, so that I don't assemble kubectl and Prometheus queries by hand after every rebuild.
2. As a platform engineer, I want the check to wait for the Hub to settle after `make cluster-up`, so that I can start it right after the apply without timing it myself.
3. As a platform engineer, I want the wait to be bounded, so that a Hub that never settles fails instead of hanging forever.
4. As a platform engineer, I want to override the settle timeout, so that a slow machine or a cold image cache doesn't cause false failures.
5. As a platform engineer, I want the check to pass as soon as the Baseline holds, so that a healthy Hub doesn't cost the full timeout.
6. As a platform engineer, I want a failure to list every Application that is not Synced, with its sync status, so that I know where to look first.
7. As a platform engineer, I want a failure to list every Application that is not Healthy, with its health status and message, so that I can tell Degraded from Missing from Progressing.
8. As a platform engineer, I want a failure to list every firing alert other than `Watchdog`, with its name and identifying labels (job, namespace, Application name), so that I can tell kind noise from a real defect.
9. As a platform engineer, I want pending alerts ignored, so that a condition still within its `for:` window doesn't fail the Baseline.
10. As a platform engineer, I want `Watchdog` to be the only allowed firing alert, so that "accepted" alerts can't creep back in as an allow-list.
11. As a platform engineer, I want a missing `Watchdog` reported as a failure, so that a broken alerting pipeline (which would make "no alerts firing" trivially true) cannot pass the check.
12. As a platform engineer, I want the check to fail clearly when Prometheus can't be reached, so that "no alerts" is never confused with "couldn't ask".
13. As a platform engineer, I want the check to fail clearly when there are no Argo CD Applications at all, so that an empty or half-bootstrapped Hub doesn't pass by vacuous truth.
14. As a platform engineer, I want stuck pods (neither Running nor Completed) listed as supporting evidence when the check fails, so that I see ImagePullBackOff or CrashLoopBackOff without another command.
15. As a platform engineer, I want the final failure report to show the state at the deadline, not every intermediate poll, so that the output stays readable.
16. As a platform engineer, I want the check to run against whatever cluster my current kubeconfig context points at, so that it works the same way the existing test suite does.
17. As a platform engineer, I want the check to find the Hub's Prometheus by what it is, not by a hard-coded namespace, so that resolving the OpenShift namespace naming (`openshift` Ticket 02) doesn't break it.
18. As a platform engineer, I want the check to reach Prometheus through the Kubernetes API, so that I need no port-forward, no host port and no fixed `/tmp` path (several copies of the repo share this machine).
19. As a platform engineer, I want Applications in every namespace considered, so that apps-in-any-namespace ApplicationSets can't hide an unhealthy Application.
20. As a platform engineer, I want the check to never change cluster state, so that I can run it against the live Hub at any time without side effects.
21. As a platform engineer, I want the existing Argo CD server test to keep working alongside the Baseline check, so that nothing already covered is lost.
22. As a maintainer adding a component to the Hub, I want the check to cover it automatically through its Application, so that I don't have to remember to extend a test.
23. As a maintainer taking a component off the Hub, I want the check to need no change, so that scope decisions stay one-line appset edits.
24. As a maintainer reviewing a change, I want a passing Baseline check to be the evidence "the Hub still comes up clean", so that I stop relying on screenshots and pasted snapshots.
25. As an agent working in the Main checkout, I want to run the Baseline check after a rebuild and get a pass/fail with reasons, so that I can verify my own changes against the real Hub.
26. As an agent working in a Lane, I want it to stay clear that `make test` needs the Main checkout's live cluster, so that I never run it from a Lane.
27. As a future CI job (`ci-testing` Ticket 01), I want the check to need nothing but a kubeconfig and the Go toolchain, so that a Hub built on a runner can be verified with the same command.
28. As a reader of `CONTEXT.md`, I want the executable check to match the glossary's definition of Baseline word for word, so that the definition and the test cannot drift apart.
29. As a platform engineer, I want the check to work for the Hub only, so that `kind-olm` and OpenShift (Target Platforms without a Baseline) are not held to it by accident.

## Implementation Decisions

- **One seam: the existing cluster test suite** (Go, Ginkgo/Gomega, client-go), run by `make test` against the live cluster through the default kubeconfig loading rules. No new test harness, no new Make target, no new language.
- **A new spec in the suite, "Hub Baseline"**, beside the existing Argo CD server spec. It contains a single `Eventually`-style assertion over the whole Baseline, polled at a short interval up to a settle timeout. All three conditions must hold in the same poll.
- **The Baseline is evaluated from three reads, all through the Kubernetes API:**
  - Argo CD `Application` resources in all namespaces, read with a dynamic client (no dependency on Argo CD's Go module). An Application meets the Baseline when its sync status is `Synced` and its health status is `Healthy`.
  - Prometheus's alerts API, reached through the Kubernetes API server's service proxy. Only alerts in state `firing` count. The set of firing alert names must be exactly `{Watchdog}`: anything else fails, and so does `Watchdog`'s absence.
  - Pods in all namespaces whose phase is neither Running nor Succeeded. This is reported as supporting evidence on failure. The Baseline's definition is Applications plus alerts; pods only explain them.
- **Prometheus discovery:** find the Hub's Prometheus Service by the labels the prometheus-operator puts on its governing Service (the `operated-prometheus` Service), across namespaces. Error out clearly if there are none or more than one.
- **Evaluation is a pure function:** the three reads produce plain data (lists of Application states, firing alerts and stuck pods), and a pure function turns that data into a verdict: met, or not met with a list of human-readable reasons. The Ginkgo spec is a thin shell: read, evaluate, assert on the verdict, and print the reasons on failure. That keeps the Baseline rule testable without a cluster.
- **Settle timeout:** defaults to 20 minutes (a fresh Hub settled in 6–15 minutes during the 2026-12-20 rebuilds) and can be overridden with an environment variable. Poll interval is around 15 seconds. On timeout the failure shows only the last poll's reasons.
- **Vacuous-truth guards:** zero Applications fails, and no reachable Prometheus fails, so neither can read as "all good".
- **Read-only:** the suite only uses get/list calls and the service-proxy GET. It never annotates, refreshes or syncs Applications.
- **Hub only:** the check asserts the Hub's Baseline. It does not try to detect the flavor. Running it against a `kind-olm` or OpenShift cluster is simply not supported (documented, not enforced).
- **`make test` keeps its contract:** needs a live cluster from the Main checkout, and is on the never-from-a-Lane list in AGENTS.md. Its description in AGENTS.md and README changes to say it is the Baseline check.
- **Glossary stays the source of truth:** the spec's name and failure messages use the `CONTEXT.md` terms (Baseline, Hub, Core Component). If the Baseline's definition changes, `CONTEXT.md` and this check change together.

## Testing Decisions

- **A good test here checks external behaviour only:** given cluster state (or the plain data read from it), does the verdict say met or not met, and are the reasons right? Tests must not depend on how the reads are paged, which client is used, or on the Hub's current component list.
- **The pure evaluation function gets table-driven unit tests** that run without a cluster: all green → met; one OutOfSync → not met naming it; one Degraded with a message → not met naming it and the message; a firing non-Watchdog alert → not met; only pending alerts → met; no Watchdog → not met; zero Applications → not met; stuck pods listed only as evidence. These are the only tests that run without a live Hub.
- **The Ginkgo "Hub Baseline" spec is the acceptance test.** It is proven by running it against a fresh Hub: `make cluster-down`, `make cluster-up`, `make test`, which must pass within the timeout. It is also proven to fail usefully once, by breaking the Baseline on a live Hub through git (for example an appset element with a non-existent chart version), observing the named failure, and reverting.
- **Prior art:** the existing Argo CD server spec in the same suite (clientset from the default kubeconfig, Gomega assertions with explanatory messages), and the promtool rule tests under `make test-prom-rules` for the table-driven, pinned-behaviour style. Pinning "a brief OutOfSync must not alert" there is the model for pinning "pending alerts don't count" here.

## Out of Scope

- Building a Hub in GitHub Actions and running the check there: `ci-testing` Ticket 01, which is waiting on whether the sealing key may live in GitHub as an Actions secret.
- A Baseline for `kind-olm`, OpenShift or the Workload Cluster. They are Target Platforms or clusters without one.
- Checking that Experiments work (Kargo promotions, Rendered Configs). The Baseline does not depend on them.
- Timing or performance assertions, such as how fast the Hub settles (`observability` Ticket 02 is waiting on a definition of "too long").
- Fixing whatever the check finds. Failures become Tickets or fixes in their own right.
- Replacing `tools/validate.sh`. That static check stays the every-push layer; this is the live layer.

## Further Notes

- Origin: the 2026-12-20 settling session, which defined the Baseline in `CONTEXT.md` and verified it by hand on five rebuilds. The last rebuild (from `wip` at `5de2934`) met it: 19 Applications Synced/Healthy, only `Watchdog` firing, no stuck pods.
- That session also showed the rule-level pitfalls the check must not hide: an alert rule that fired after every push (fixed, pinned by a promtool case), and `TargetDown` noise from kind's control plane (fixed in the tofu kind config). A Baseline check run after a push-heavy session would have caught the first one.
- `ci-testing` Ticket 02 points here; it is resolved when this spec ships.
