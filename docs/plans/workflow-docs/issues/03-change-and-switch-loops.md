# 03 — The Change and Switch git server loops

Status: done
Blocked by: 02

**What to build:** a reader can run the Change loop (edit, commit, push to
the Git server, Argo CD syncs, check the Baseline — on Gitea and on GitHub)
and switch a running Hub between Git servers from the workflow doc. Both
loops link to the README's "Choosing the Hub's git server" for the
mechanics instead of restating them. "fast loop" gives way to "Change loop"
in the README, the Makefile's help text and comments, and the Kargo
promotion doc (history in findings and Plans stays as written).

- [x] Both loops follow the spec's shape.
- [x] No current doc or help text says "fast loop".
- [x] The drift guard (01) passes.

## Comments

2026-12-21 — Done. Change: `gitea-push` then `make test` (GitHub: `git
push origin wip`, picked up on Argo CD's next poll), with a short note on
what the push rewrites and seeds, and `set-gitops-rev` for following
another branch. Switch git server: `gitops-switch TO=…`, `gitea-hub`, and
`gitops-push` for another server. Both link to the README's *Choosing the
Hub's git server* for the mechanics. "fast loop" is gone from the README,
the Makefile, the Kargo promotion doc and AGENTS.md (whose line about
kind's past now says "quick test bed"); only the glossary's _Avoid_ keeps
it. The drift guard passes.
