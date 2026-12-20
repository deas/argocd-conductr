# Issue tracker: local markdown

How this repo records Plans and Tickets, for people and for skills.

- The Backlog is `docs/TODO.md`: loose ends that are not Tickets yet, and an
  index of the Tickets waiting on a human. A human closes its items; an agent
  adds what it finds there and keeps the index in step when a Ticket's
  status changes.
- A Plan is `docs/plans/<slug>/`: `spec.md` (a PRD, if a skill calls it that)
  plus one Ticket per file at `issues/NN-<slug>.md`, numbered from `01`.
  There is no `.scratch/`.
- The header lines go under the title: `Status:`, `Blocked by:` (`none` or
  `NN, NN`), and optionally `Type:`. Comments go under `## Comments` at the
  bottom.
- "Publish to the issue tracker": write the file under `docs/plans/<slug>/`.
- "Fetch the ticket": read the file at the path or number given.
- /wayfinder: the map is `docs/plans/<effort>/map.md`. The frontier is the
  Tickets that are `ready-for-agent`, unblocked and unclaimed, lowest number
  first. To claim one, set `Status: claimed @<name>` and save. To resolve
  one, add `## Answer`, set `Status: done`, and add a gist and a link to the
  map's Decisions-so-far.

## Status values

The first word of a Ticket's `Status:` line is one of these. A note may
follow after ` — `.

| Status | Meaning |
| --- | --- |
| `needs-triage` | a human has not looked at it yet |
| `needs-info` | waiting for an answer from a human |
| `ready-for-agent` | fully specified; an agent may take it |
| `ready-for-human` | needs a human's hands or a decision |
| `claimed @<name>` | being worked; set and committed before any work |
| `done` | every acceptance criterion checked, evidence on the branch |
| `wontfix` | will not be done; the note says why; set by a human |

A Ticket is unblocked when every Ticket in its `Blocked by:` is `done` or
`wontfix`. One Ticket per agent is `claimed` at a time. If the work turns up
something new, add a Ticket rather than widening the current one. Ticket
numbers are never reused.
