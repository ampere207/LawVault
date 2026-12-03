# ipfs

Two Kubo nodes (`ipfs0`, `ipfs1`) + two IPFS Cluster peers (`cluster0`, `cluster1`, replication factor 2) on a
**private** swarm (spec §10.4). `make bootstrap` generates `swarm.key` here (git-ignored, never committed) and the
cluster secret in `infra/.env`. No public gateway; the API (P1.2) is the only client.

IPFS does not by itself guarantee availability or confidentiality — pinning, replication, encryption (LVENC1)
and monitoring do.
