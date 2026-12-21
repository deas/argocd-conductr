# 03 — The Change and Switch git server loops

Status: claimed @claude
Blocked by: 02

**What to build:** a reader can run the Change loop (edit, commit, push to
the Git server, Argo CD syncs, check the Baseline — on Gitea and on GitHub)
and switch a running Hub between Git servers from the workflow doc. Both
loops link to the README's "Choosing the Hub's git server" for the
mechanics instead of restating them. "fast loop" gives way to "Change loop"
in the README, the Makefile's help text and comments, and the Kargo
promotion doc (history in findings and Plans stays as written).

- [ ] Both loops follow the spec's shape.
- [ ] No current doc or help text says "fast loop".
- [ ] The drift guard (01) passes.
