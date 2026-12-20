# 07 — Look into the open Dependabot alert

Status: ready-for-human
Blocked by: none

GitHub reports one moderate Dependabot alert on the default branch (`main`):
https://github.com/deas/argocd-conductr/security/dependabot/1 — not yet
looked at (`gh` is not authenticated in the agent's shell). Check whether it
still applies on `wip`.

## Comments

- 2026-12-20 — Triaged and fixed. `gh` is still not authenticated, so the
  alert itself was not read. The only manifest here that Dependabot alerts
  on is `go.mod` (the Baseline check's test suite), and its early-2025 pins
  matched many advisories (golang.org/x/net 0.38.0, x/crypto 0.36.0,
  x/text 0.23.0, x/sys 0.31.0, k8s.io/client-go 0.33.1), so whichever one
  GitHub shows is among them. Exposure was low: the Go code is a test-only
  client of a local Hub. Bumped to the latest releases (client-go/api/
  apimachinery 0.38.0, ginkgo 2.39.1, gomega 1.47.1, x/net 0.65.0, x/crypto
  0.61.0, x/text 0.45.0, x/sys 0.51.0); all 84 modules then check clean
  against the Go vulnerability data. `go` directive is now 1.27.0 (client-go
  0.38 needs it; CI's runner Go fetches that toolchain via GOTOOLCHAIN=auto).
  `make test` passes on the live Hub.
- The alert is on `main`, so it closes only when `wip` reaches `main`
  (promotion-gitops Ticket 04).
- 2026-12-20 — Left open on purpose: the alert itself still needs a look
  by someone with access to the repo's Security tab.
