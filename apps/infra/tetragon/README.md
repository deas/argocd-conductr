# Tetragon

A Trial on the Hub, `kind-helm` only
([trials 07](../../../docs/plans/trials/issues/07-tetragon-runtime-security.md)):
runtime security in the orders namespaces. This app is the agent; its
policies, alert and dashboard are the
[`tetragon-policies`](../tetragon-policies) app.

| Policy | Matches | `orders-test` | `orders-prod` |
| --- | --- | --- | --- |
| `shell-or-package-manager` | a shell, `busybox` or package manager starting | killed | reported |
| `sensitive-file-write` | a write to `/etc/passwd`, `shadow`, `group`, `sudoers` or cron | reported | reported |
| `privilege-gain` | `setuid(0)` or `setgid(0)`, runc left out | reported | reported |

Each policy carries its namespace in its name (`…-orders-test`), because a
shell started by `kubectl exec` is still `runc`, with no pod, when the
policy sees it. Any match fires `TetragonPolicyMatched` for 10 minutes, and
the Baseline fails while it fires.

Raw events, only what a policy matched:

```sh
kubectl -n kube-system logs ds/tetragon -c export-stdout
kubectl -n kube-system exec ds/tetragon -c tetragon -- tetra tracingpolicy list
```

The orders image has no shell, so a test goes through a debug container:

```sh
pod=$(kubectl -n orders-test get pod -o name | head -1)
kubectl -n orders-test debug "$pod" --image=python:3.13-slim --container=dbg -- sleep 3600
kubectl -n orders-test exec "${pod#pod/}" -c dbg -- sh -c true   # exit 137
kubectl -n orders-test delete "$pod"                             # drops the debug container
```

Grafana's "Tetragon policies" dashboard shows matches by policy, namespace
and binary, and the agent's CPU and memory.
