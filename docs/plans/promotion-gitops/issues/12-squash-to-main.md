# 12 — Script the squash of `wip` onto `main`

Status: done
Blocked by: none

**What to build:** one command, `tools/squash-to-main` with a make target
next to it, that makes a single commit on local `main`. That commit holds
`wip`'s files with the tracked branch switched to `main`. The command
never pushes.

Done by hand on 2026-12-21 (`ee47291`, the squash of `wip` at `d0284c3`) and
validated on every cluster:

```sh
git switch main
git read-tree -u --reset wip
make set-gitops-rev REV=main
sed -i 's/^\(\s*branch: \)wip$/\1main/' assets/kargo/manifest-kargo.yaml
git grep -nE '(evision|branch): *"?wip"?$' -- envs assets   # must be empty
git add -A && git commit
```

Why it works this way:
- `git merge --squash` would replay `wip`'s history against the previous
  squash and conflict. Taking `wip`'s files directly cannot conflict.
- The squash and the switch go into one commit. If a `main` that still
  names `wip` were pushed, a Hub tracking `main` would re-point itself,
  because the root app manages its own manifest.
- The commit leaves `wip`'s history, including `c6b5ce0`, out of `main`.

The rules this relies on (write them down in `docs/workflow.md`):
- Nothing is ever committed to `main` except these squashes. The next
  `read-tree` would overwrite anything else.
- `main` is never merged into `wip`.

Acceptance criteria:
- [x] The script refuses to run with a dirty working tree, or if `wip` is
      not a local branch. It returns to the branch it started on.
- [x] Afterwards, `git diff wip main` touches only tracked-branch pins, and
      the script fails if it touches anything else.
- [x] The commit message names the `wip` commit it squashes.
- [x] `docs/workflow.md` describes the round: squash, static checks,
      validate, push `main`, return to `wip`. It also covers how to point a
      kept Hub at `main` and back.
- [ ] (moved to ticket 10) Once Ticket 10 lands, the branch switch drops out and the script is
      only `read-tree` and commit.

## Comments

2026-12-21: `tools/squash-to-main`, `make squash-to-main`, and the "Release
to main" round in `docs/workflow.md` (also a row in AGENTS.md's loop
index). Tried only in scratch clones, so the real local `main` did not move:
it made one commit with the 43 pin changes and returned to `wip`. It
refused a dirty tree and a missing local `main`. A planted non-pin line that
`set-gitops-rev` also rewrites made it abort, print that line and leave
`main` untouched. Run again with nothing new, it says so and commits
nothing. The last criterion depends on ticket 10 and is listed there.
