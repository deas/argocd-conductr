# 05 — A loop index in AGENTS.md and the Copilot instructions

Status: done
Blocked by: 03, 04

**What to build:** an agent orients from `AGENTS.md` alone. Its command
table becomes a six-line loop index — loop, core command, Main checkout
only — plus a link to the workflow doc, and it gains the rule "change a
target, update the workflow doc". The worktrees section keeps its policy lists
and adds that a worktree is not the Main checkout, so the index's column
applies to it. The Copilot instructions get the same index, without worktree
wording.

- [x] Neither file keeps a separate command table.
- [x] The index and the workflow doc agree on the six loops.
- [x] The drift guard (01) passes.

## Comments

2026-12-21 — Done. AGENTS.md's "Common commands" table and CI paragraph
became "Workflow: the loops": a six-row index (loop, core commands, Main
checkout only), the link, and the rule to update the workflow doc with a
target change. The worktrees section gained one bullet: a worktree is not the Main
checkout, so Static checks is its loop; its policy lists stay. Copilot's
Commands section got the same index; its worktree sentence became "never from
any other checkout". `make test-watch` and `make install-tools` left the
tables (`make` lists them; the workflow doc names `install-tools` under
Needs). The drift guard passes.
