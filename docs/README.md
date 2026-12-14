---
sidebar_position: 1
---


# MC_Mod_DevSecOps

## Legal Notice & Minecraft EULA

This repository serves strictly as a technical demonstration and educational example of how to run a containerized Minecraft server using Docker and Docker Compose.

* **No Software Redistribution:** This project does not include or redistribute the official `server.jar` from Mojang/Microsoft, nor any modified game or server files. The Docker build process fetches the server binary directly from Mojang's official servers.
* **User Responsibility & EULA Agreement:** By setting the environment variable `MC_EULA=true` (in your `.env` file), the operator of the container explicitly agrees, on their own responsibility, to the [Minecraft End User License Agreement (EULA)](https://www.minecraft.net/en-us/usage-guidelines), the Microsoft Services Agreement, and the Microsoft Privacy Statement.
* **Trademarks & Disclaimer:** *Minecraft* is a trademark of Mojang AB / Microsoft Corporation. This project is not affiliated with, endorsed, or sponsored by Mojang AB or Microsoft. All intellectual property rights to the Minecraft server software remain exclusively with Mojang AB and Microsoft. 

## Minecraft Java Server MariaDB via Docker Context

This project deploys a memory-optimized **Minecraft Java MC_Mod_DevSecOps** paired with a **MariaDB** database onto a remote Server using Nginxs as a high-performance, open-source HTTP web server, **Docker Compose** with **Docker Context**.
All containers, world volumes, and internal networks are orchestrated directly from a local Windows PowerShell environment over SSH without copying configuration files to the VPS.

## Table of Contents
- [Prerequisites](#prerequisites)
- [Features](#features)
- [Quickstart](#quickstart)
- [Usage & Operations](#usage--operations)
- [Additional Documentation](#additional-documentation)
- [References & Knowledge Sources](#references--knowledge-sources)


## Prerequisites
To clone and deploy this repository, you need:
- **Git** installed locally to clone the repository.
- **Docker Desktop / Docker CLI** installed locally (supporting `docker --context` and `docker compose`).
- **SSH access** to a Linux VPS running **Docker Engine** with at least **2.5–3 GB of free RAM** (configured for `MEMORY: 2G` ).
- **VS-Code / PyCharm / PowerShell** (Windows) or a compatible terminal.




## Features
- **Remote Deployment (`-c V-Server`):** Runs `Docker-compose.yaml` locally against the remote VM Docker daemon over SSH—no manual file transfers required.
- **Memory-Optimized (`2G` + Aikar's Flags):** Tuned especially for a VM with less than ~3GB free RAM alongside existing containers.
- **Plugin-Ready MariaDB (`mc_db`):** Provides an isolated relational database on `internal_network` for server plugins.
- **(`.gitignore` & `.dockerignore`):** Keeps `.jar` and `.env` secrets out of Git and Docker contexts.

## Quickstart
Follow these steps to launch the server (see **[docs/01_Setup.md](./docs/01_Setup.md)** for full details):

1. **Clone the repository** locally and open it in PyCharm or PowerShell.
1. **Generate `.gitignore`**.
1. **Create `.dockerignore`** to exclude `.venv`, `.git`, `.env`, `docs`, `static`.
1. **Download the official** [minecraft_server.26.4](https://www.minecraft.net/de-de/download/server)
1. **Copy `example.env` to `.env`** in the root directory and configure `MEMORY=2G`, `EULA=TRUE`, and database passwords.
1. **Verify your remote Docker Context** (`V-Server`) and ensure `internal_network` exists on the VPS.
1. **Deploy the stack** from PowerShell: `docker -c V-Server compose -f Docker-compose.yaml up -d`.
1. **Check internal network**
1. **Open TCP port `8888`** in the VM ufw firewall (`sudo ufw allow 8888/tcp`).
1. **Monitor startup logs** (`docker -c V-Server compose logs mc-server`) , then connect via `<V_SERVER_IP>:8888`.
1. **Check if it works ** `pip install mcstatus` , `python -m mcstatus YourIP:8888`

## Usage & Operations
Docker Context is reachable and executed from PowerShell using your `-c V-Server` flag:

change in your directory

```powershell
# Check status of 'minecraft' and 'mc_db'
docker -c V-Server compose ps

# Stream live Minecraft server logs
docker -c V-Server compose logs -f mc-server
```

For live console access (`/op`, `/whitelist`), world backups see **[docs/02_Usage.md](./docs/02_Usage.md)**. For full command tables, see **[docs/03_Commands.md](./docs/03_Commands.md)**.

## Additional Documentation
- **[01_Setup.md](01_Setup.md)** – Installation guide, `.env` template, `Docker-compose.yaml`, and firewall rules.
- **[02_Usage.md](./docs/02_Usage.md)** – Live console access, world/database backups, updates, and crash recovery tests.
- **[03_Commands.md](./docs/03_Commands.md)** – Tabular reference for PowerShell (`-c V-Server`) and Linux UFW commands.
- **[04_Architecture.md](./docs/04_Architecture.md)** – Technical breakdown of `itzg/minecraft-server`, 2 GB RAM sizing, and MariaDB vs. MySQL.
- **[05_Checklist.md](./docs/06_Checklist.md)** – Developer-Academie Checklist 

# References & Knowledge Sources

- **Official Minecraft Server & Usage Guidelines:**
  - [Minecraft Java Edition Server Download](https://www.minecraft.net/de-de/download/server) – Official source for the `server.jar` binary (fetched during the Docker image build) and EULA terms.
  - [Minecraft Usage Guidelines](https://www.minecraft.net/de-de/usage-guidelines) – Official Mojang/Microsoft guidelines covering server hosting, mods, and community content.
  - [Minecraft End User License Agreement (EULA)](https://minecraft.net) – Legal terms accepted via `MC_EULA=true`.

- **Minecraft Server Configuration, Tuning & Requirements:**
  - [Minecraft Wiki – Setting up a Java Edition Server](https://minecraft.wiki/w/Tutorial:Setting_up_a_Java_Edition_server) – Covers headless Java setup, startup flags (`-Xmx` / `-Xms`), `ops.json`, `whitelist.json`, and security best practices.
  - [Minecraft Wiki – Docker Setup Reference](https://minecraft.wiki/w/Tutorial:Setting_up_a_Java_Edition_server#Docker_(optional)) – Reference concepts for containerized Java Edition servers (`tty`, `stdin_open`, `/data` persistence).
  - [Minecraft Wiki – `server.properties` (Java Edition)](https://minecraft.wiki/w/Server.properties#Java_Edition) – Complete key-value reference for server configuration, whitelist enforcement, and port settings.
  - [Minecraft Wiki – Dedicated Server Requirements](https://minecraft.wiki/w/Server/Requirements/Dedicated) – Hardware, RAM, CPU single-thread, and bandwidth sizing guidelines.
  - [Minecraft Forum – Server Support & Administration](https://minecraftforum.net) – Community troubleshooting for server administration and runtime errors.

- **Java Runtime & Container Infrastructure:**
  - [Wikipedia – OpenJDK Builds](https://en.wikipedia.org/wiki/OpenJDK#OpenJDK_builds) – Overview of open-source OpenJDK distributions (e.g., Eclipse Temurin) used as the base runtime in the `Dockerfile`.
  - [Docker Hub – MariaDB Official Image](https://docker.com) – Environment variables (`MARIADB_*`) and persistent `/var/lib/mysql` volume storage.
  - [Docker Docs – Docker Context](https://docker.com) – Remote SSH deployment and management (`docker --context V-Server`) directly from a local workstation.
  - [LinuxServer.io – Container & Compose Patterns](https://docs.linuxserver.io/images/docker-luanti/#docker-compose-recommended-click-here-for-more-info) – Reference for clean Docker Compose service structure, volume mapping, and restart policies.

---

## Legal Notice & Disclaimer

This repository serves strictly as a technical demonstration and educational example of how to operate a containerized Minecraft server using Docker and Docker Compose.

* **No Software Redistribution:** This project does not include or redistribute the official `server.jar` from Mojang/Microsoft, nor any modified game or server files. The server binary is downloaded directly from Mojang's official servers during the image build.
* **User Responsibility & EULA Agreement:** By setting `MC_EULA=true` in the `.env` file, the operator of the container explicitly agrees, on their own responsibility, to the [Minecraft EULA](https://minecraft.net), the Microsoft Services Agreement, and the Microsoft Privacy Statement.
* **Trademarks & Ownership:** *Minecraft* is a trademark of Mojang AB / Microsoft Corporation. This project is not affiliated with, endorsed, or sponsored by Mojang AB or Microsoft. All intellectual property rights to the Minecraft server software remain exclusively with Mojang AB and Microsoft.
