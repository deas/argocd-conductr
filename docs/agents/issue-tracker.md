# Issue tracker: Backlog.md

How this repo records Plans and Tickets, for people and for skills. Tickets
are plain files in git. The tool for them is
[Backlog.md](https://github.com/MrLesk/Backlog.md) 2.1.1, command `backlog`.
Change a Ticket with it, not by editing the file. Where the tool's own guide
(`backlog agent-instructions`) differs from this file, this file wins.

| What | Where |
| --- | --- |
| Open Tickets | `docs/backlog/tasks/`, one file each, IDs `ARGO-n` |
| Finished Tickets, cleared away | `docs/backlog/completed/` |
| Dropped Tickets | `docs/backlog/archive/tasks/` |
| Untriaged Tickets | `docs/backlog/drafts/` |
| A Plan | `docs/plans/<slug>/spec.md`; its Tickets carry the milestone `<slug>` |

A Ticket that existed before this tool has its old name in its title:
`networking 03: …` is what older text calls Ticket 03 of the `networking`
Plan. Find it with `backlog search "networking 03"`.

`docs/TODO.md` is frozen: nothing is added to it. When someone picks up one of
its items, the item becomes a Ticket and leaves the file.

## Status values

| Status | Meaning | Set by |
| --- | --- | --- |
| `ready-for-agent` | fully specified; an agent may take it | the operator, or the agent that cut the Plan |
| `claimed` | being worked on, by the assignee | the agent that takes it |
| `needs-human` | waits for the operator, and has an open question that says what for | an agent |
| `in-review` | finished by the agent; the branch or pull request is in its references | the agent that did it |
| `done` | merged | the operator |

## The loop

1. **Find work:** `backlog task list --ready --plain` lists what is ready and
   not blocked. First look for `needs-human` Tickets whose question has been
   answered, and act on the answer.
2. **Claim it:** `backlog task edit ARGO-1 -s claimed -a @<name>`, then commit
   and push before you start. If the command says that someone holds the
   Ticket, take another one. Hold one at a time.
3. **Work and check it** as `AGENTS.md` says. Tick a criterion when it holds
   (`--check-ac 2`), and put what you observed in a comment
   (`--comment "…"`).
4. **Hand it back:** push the branch, then
   `-s in-review --add-ref <its address>`, commit and push. An agent never
   sets `done`.
5. **The operator** merges, sets `done` and commits that. `backlog cleanup`
   clears finished Tickets away.

- **To ask the operator,** set `needs-human` and run
  `backlog task ask ARGO-1 "…"`. Ask for one act or decision, and say what
  happens then.
- **New work** you come across is a draft: `backlog task create "…" --draft`.
  If it belongs to the Plan you work on, make it a Ticket with `-m <slug>`.
  Do not widen the current one.
- **Dropping a Ticket** is the operator's call: the reason in a comment, then
  `backlog task archive`.
- **`onStatusChange` is banned,** in Tickets and in `backlog.config.yml`: the
  tool runs its text as a shell command. `make check-tickets`
  refuses it, and CI runs that.
- This repo is public, and so is every Ticket, question and comment: no
  secrets, no names of private repos, hosts or people.

## What a skill needs

- "Publish to the issue tracker": `backlog task create "<title>" -d "<what to
  build>" --ac "<one checkable fact>" -m <slug> -s ready-for-agent`, with
  `--dep ARGO-n` for a blocker. A new Plan first needs
  `backlog milestone add <slug>`.
- "Fetch the ticket": `backlog task view ARGO-n --plain`.
- /wayfinder: the map is `docs/plans/<effort>/map.md`. The frontier is
  `backlog task list --ready --plain`. To resolve a Ticket, put the answer in
  a comment, set `in-review`, and add a gist to the map's Decisions-so-far.
