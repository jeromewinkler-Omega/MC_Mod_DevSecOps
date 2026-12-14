---
sidebar_position: 5
---

# 04 – Architecture & Technical Deep Dive

## RAM Budgeting on a Multi-Stack VPS (2.9 GB Free RAM)
Java Virtual Machines (JVMs) allocate heap memory (`MEMORY: 2G`) plus native metaspace, thread stacks, and overhead (~300–500 MB). On a host with **2.9 GB free RAM** :
- **`MEMORY: 2G`:** Provides sufficient heap for 2–5 concurrent players while leaving ~500–800 MB headroom for `mc_db` and the Linux kernel.
- **`USE_AIKAR_FLAGS: "true"`:** Applies G1GC garbage collection tuning to minimize lag spikes during world generation.


## Database Choice: MariaDB (`mc_db`) for Minecraft Plugins
While Vanilla Minecraft stores worlds as flat region files in `/data`, server plugins (*other*) rely on SQL databases for fast lookups and cross-server syncing.
- **MariaDB 11.8** was chosen over MySQL due to its lower baseline RAM footprint on a memory-constrained VM, built-in thread pooling for concurrent plugin queries.
- Naming the service and container `mc_db` avoids collisions with the other existing `seed_db` container on `internal_network`.
- *(Optional Optimization)*
