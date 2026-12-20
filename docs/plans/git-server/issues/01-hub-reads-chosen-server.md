# 01 — The Hub reads its config from Gitea or another server

Status: ready-for-agent
Blocked by: none

**What to build:** a user switches a running Hub from GitHub to the
in-cluster Gitea (or another server) and back, and from then on an edit in
the checkout reaches the Hub by pushing to that server, without GitHub. See
`../spec.md` for the settled decisions.

- A push target: pushes the current branch to the chosen server through a
  temporary clone with the repo URLs in `envs/*` rewritten (force push;
  creates the Gitea repo if missing). It also seeds `rendered` there if that
  branch is missing, unrewritten and never overwritten.
- A switch target: points the root app at the chosen server, or back at
  GitHub. For Gitea, pushes reach it through a free-port port-forward
  (`tools/host-port --free`), while Argo CD reads the in-cluster URL.
- A tofu variable for the repo URL the root app starts from (default
  GitHub), used by `envs/app-root.tmpl.yaml`, for an external server.

- [ ] After switching to Gitea, every Hub app's source is the Gitea URL, and
      the Hub is Synced/Healthy.
- [ ] An edit committed in the checkout and pushed with the push target is
      synced to the Hub; GitHub's `wip` is unchanged.
- [ ] Switching back to GitHub restores the GitHub URLs everywhere.
- [ ] `make test` passes on the Hub while it reads from Gitea.
- [ ] The README documents the choice and the loop; AGENTS.md lists the
      new targets (and which a Lane must not run).
