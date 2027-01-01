# Backlog

> **Frozen on 2027-01-01.** Tickets are in [`backlog/`](./backlog), and nothing
> is added here. When someone picks up an item below, it becomes a Ticket and
> leaves this file: see [`agents/issue-tracker.md`](./agents/issue-tracker.md).
> `backlog task list -s needs-human --plain` lists the Tickets that wait on a
> human.

## Loose ends

Cold starts and images (moved from the README):

- [ ] Rebuild a cluster from cached images: remove everything Argo CD
      installed but keep the kind node, so the next sync pulls nothing.
- [ ] Try kind's [local registry](https://kind.sigs.k8s.io/docs/user/local-registry/)
      and `kind load` for images we build ourselves.

kind-olm:

- [ ] kind-olm publishes Argo CD on the fixed host port 11080
      (`extra_port_mappings` in `tf/terraform-batman.tfvars`, NodePort
      31080, set by hand with `argocd-update-nodeport`, `tf/README.md`),
      not on a port picked per checkout like the Hub (`publish_argocd`);
      two copies of the repo on one machine collide.
