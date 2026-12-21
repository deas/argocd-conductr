# 12 — Script the squash of `wip` onto `main`

Status: ready-for-agent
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
- [ ] The script refuses to run with a dirty working tree, or if `wip` is
      not a local branch. It returns to the branch it started on.
- [ ] Afterwards, `git diff wip main` touches only tracked-branch pins, and
      the script fails if it touches anything else.
- [ ] The commit message names the `wip` commit it squashes.
- [ ] `docs/workflow.md` describes the round: squash, static checks,
      validate, push `main`, return to `wip`. It also covers how to point a
      kept Hub at `main` and back.
- [ ] Once Ticket 10 lands, the branch switch drops out and the script is
      only `read-tree` and commit.
