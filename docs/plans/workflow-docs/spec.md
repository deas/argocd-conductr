# The Makefile-driven workflow, documented as loops

Status: done

## Problem Statement

The root Makefile is the front door (`tooling-dx` 01, 05), and `make help`
lists its ~60 targets. What no doc presents is the *workflow*: the few
end-to-end sequences a human or agent actually runs, what each one acts on,
and whether it needs the Main checkout. That knowledge is spread over the
README's Usage section, the `AGENTS.md` command table and a shorter Copilot
copy that has already drifted from it. Docs can also name targets that no
longer exist, and nothing notices.

## Solution

One "how it works" doc, `docs/workflow.md`, beside `docs/kargo-promotion.md`
and `docs/vind.md`, describes six **loops**. The other docs point at it
instead of keeping their own command tables. A cluster-free unit test keeps
every documented `make` target real.

## Decisions (grilling session, 2026-12-21)

- **Loops, not a target reference.** `make help` stays the only list of
  targets; anything not in a loop is left to it, said in one sentence.
- **Six loops:** Static checks, Bring up, Change, Switch git server,
  Promote, Tear down. Variants live inside their loop (kind-olm, the
  Workload Cluster with `kargo-connect`, vind as experimental), with less
  weight than the Hub. An **Operate** toolbox (admin login, sync on/off,
  alerts, images) follows the loops.
- **Loop shape:** Purpose, Steps, Acts on (Hub, Workload Cluster, kind-olm,
  Gitea, GitHub or nothing), Main checkout only (yes/no), Needs, Done when,
  and an optional see-also line for a well-known trap. No durations, no
  failure catalogues.
- **Public vocabulary.** The repo is public; the maintainer's worktree
  tooling is not the repo's. Public docs say "Main checkout only"; `AGENTS.md`
  keeps a worktree section as agent policy and notes that a worktree is not
  the Main checkout.
- **Glossary:** `CONTEXT.md` gains Main checkout, Tracked branch, Git server
  and Change loop ("fast loop" is avoided). "Front door" and "engine" stay
  out: they are implementation, not domain.
- **README:** Usage becomes a quickstart plus a link. "Choosing the Hub's
  git server" stays as the one explanation of the git-server mechanics
  (other docs cite it); the loops link to it. "Quick sync experiments" stays.
- **`AGENTS.md` and Copilot:** their command tables become a six-line loop
  index plus a link, and `AGENTS.md` gains the rule "change a target, update
  `docs/workflow.md`".
- **Drift guard:** a unit test (label `unit`) fails when the README,
  `AGENTS.md`, Copilot or `docs/*.md` name a `make` / `make -C tf` target
  that is not a documented target. Plans (`docs/plans/**`) and findings
  (`docs/finding-*.md`) are dated records and are not checked. No reverse check: new targets need not be documented beyond
  `make help`.
- **No ADR:** easy to reverse.

## Out of Scope

- Removing the maintainer's tooling vocabulary from `AGENTS.md` and Copilot
  (done 2026-12-23: `AGENTS.md` says "worktree").
- Renaming or restructuring Makefile targets.
