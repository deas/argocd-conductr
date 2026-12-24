# 14 — `main` is the only long-lived branch

Status: done
Blocked by: none

Main checkout only: it moves the Hub from `wip` to `main`.

**Why:** ADR 0002, decisions 1, 2 and the retirement of `wip`. The branch a
cluster reads is written into git, so every release squashed `wip` onto
`main` and renamed about 43 pins in one commit. `make gitea-push` already
pushes the checked-out branch as the Tracked Branch, so the name never had
to differ. `main`'s tree is today `wip`'s tree with the pins on `main`
(`0dbf8ea`, the squash of `wip@a2b8157`).

**What:**

- [x] `wip` names `main`: one last commit on `wip` moves the pins
      (`make set-gitops-rev REV=main`, the Warehouses' `branch:` in
      `assets/kargo/manifest-kargo.yaml`).
- [x] `main`'s head is one merge commit with two parents, the old `main`
      and `wip`, and `wip`'s tree: `git diff wip main` is empty, and
      `git push origin main` is a fast-forward. For example
      `git merge --ff-only $(git commit-tree wip^{tree} -p main -p wip -m …)`
      on `main`. No history is rewritten; the dead kubeconfig in `c6b5ce0`
      stays, accepted (Ticket 04).
- [x] The commits ADR 0001 cites (`1402f13`, `05b634e`, `c6b5ce0`, …)
      resolve from `main`.
- [x] The Hub reads `main`: `make gitea-push` from `main`, the root app
      re-pointed (the patch `docs/workflow.md` gives today, or a rebuild),
      `make kargo-setup`, then `make test` passes.
- [x] Gone: `make set-gitops-rev`, `make squash-to-main`,
      `tools/squash-to-main`, the "Release to main" loop and its two rules.
      `docs/workflow.md` gets the Release in their place: `make test`, then
      `git push origin main`.
- [x] The guard (`test/tracked_branch*.go`, Ticket 09) checks on every
      branch, worktrees included, that the pins name `main`. `rendered` and
      `stage/*` stay out of its scope until Tickets 16 and 17.
- [x] Worktrees are cut from `main`; AGENTS.md says so. The open
      worktrees (`feature-ci-rehearsal`, `feature-nightly-rebuild`) merge into
      `main` without a rebase: their history is part of `main`'s.
- [x] Docs name no working branch and point at ADR 0002: README (Decisions,
      "Choosing the Hub's git server"), AGENTS.md,
      `.github/copilot-instructions.md`, `docs/workflow.md`,
      `docs/kargo-promotion.md`, `docs/vind.md`, `test/README.md`. They say
      what `GIT_SERVER=github` now means: GitHub's `main`, not the checkout.
- [x] Static checks pass on `main`; CI is green on the pushed `main`.
- [x] After the push, and only when the human says so: `wip` deleted
      locally and on `origin`. The local `backup/wip-before-reword` is the
      human's to keep or delete.
- [x] Ticket 04 set to `done`; Ticket 10 is the human's to set `wontfix`.

## Comments

2026-12-23: Written from the grilling session that led to ADR 0002.

2026-12-23 (agent): Local part done, on `main`, nothing pushed.

- `87a4a49` on `wip` moved the 44 pins (`make set-gitops-rev REV=main`, the
  two Warehouses); `8957946` retired `set-gitops-rev`, `squash-to-main` and
  `tools/squash-to-main`, made the guard check `main` on every branch (no
  more skip, no CI branch lookup), cut worktrees from `main` and updated the
  docs. AGENTS.md and copilot-instructions now point at ADR 0002.
- `9daeb1a` on `main`: the merge commit, parents `0dbf8ea` and `wip`, tree
  `wip`'s. `git diff wip main` is empty, `origin/main` is its ancestor (the
  push is a fast-forward), and `1402f13`, `05b634e`, `c6b5ce0` resolve.
- The Hub reads `main`: `make gitea-push` from `main`, root re-pointed with
  the patch, `make kargo-setup` (Warehouses `cluster` and `orders` on
  `main`), every app Synced/Healthy, `make test` passes.
- Static checks pass on `main`: unit tests, `lint`, `gator-verify`,
  `policy-check`, `test-prom-rules`, `shared-pins`, `rehearsal` for
  kind-helm, kind-olm, vind-helm and workload.
- `gitea-push` printed "git@github.com: Permission denied" while listing
  GitHub's `rendered`/`stage/*` to seed missing ones; the agent session has
  no GitHub key. Gitea already had them, and the push to Gitea succeeded.

Left for the human: `git push origin main` and green CI on it, then delete
`wip` locally and on `origin`, set Ticket 04 to `done` and this Ticket to
`done`. The open worktrees merge into `main` without a rebase.

2026-12-24: `main` pushed (`a7364a5`), CI green (run 51534569366). Left:
delete `wip` locally and on GitHub when the human says so, then set this
and Ticket 04 `done`.

2026-12-24: the local `wip` is deleted (was `8957946`, merged in `main`).
Left: `wip` on GitHub, the human's push.

2026-12-24: the human deleted `wip` on GitHub; GitHub holds `main` and
`stage/cluster-prod` only. Done, with Ticket 04.
