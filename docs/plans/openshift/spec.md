# OpenShift

No Backlog item yet. This Plan collects the open ideas for one area, as Tickets
a human has not triaged. They came from the "OpenShift" section of the old
`docs/TODO.md`, which commit `62ac5f1` removed.
Its Tickets are in `docs/backlog/`, under the milestone
`openshift`, and this spec adds nothing beyond them.

OpenShift is a secondary Target Platform (2026-12-21): full cluster rebuild
cycles on it are too slow for the fast loop, so `kind` is where the platform
is built and verified. Tickets 01 and 03-07 need a `crc` cluster and are
parked (`wontfix`); 02, the namespace naming, matters on kind too and stays open.
