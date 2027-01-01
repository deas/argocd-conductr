# Triage labels

The labels are Ticket statuses, set with `backlog task edit <ID> -s <status>`.

| Role in the skills | What to do here |
| --- | --- |
| `needs-triage` | make it a draft: `backlog task create "…" --draft` |
| `needs-info` | `needs-human`, and ask with `backlog task ask` |
| `ready-for-agent` | `ready-for-agent` |
| `ready-for-human` | `needs-human`, and ask for the one act with `backlog task ask` |
| `wontfix` | the operator's call: the reason in a comment, then `backlog task archive` |

The other statuses (`claimed`, `in-review`, `done`) are in
[`issue-tracker.md`](./issue-tracker.md).
