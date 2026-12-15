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

A containerized **Minecraft Java Edition Server** deployed remotely to a Linux VPS via **Docker Compose** and **Docker Context** (`V-Server`). All containers and persistent world volumes (`mc_data`) are orchestrated directly from a local Windows PowerShell environment over SSH without manually copying configuration files to the server.

## Table of Contents
- [Prerequisites](#prerequisites)
- [Features](#features)
- [Quickstart](#quickstart)
- [Usage](#usage--operations)
- [Additional Documentation](#additional-documentation)
- [References & Knowledge Sources](#references--knowledge-sources)

---
## Prerequisites
To clone and deploy this repository, you need:
- **Git** installed locally to clone the repository.
- **Docker Desktop / Docker CLI** installed locally (supporting `docker --context` and `docker compose`).
- **SSH access** to a Linux VPS running **Docker Engine** with at least **2.5–3 GB of free RAM** (configured for `MEMORY: 2G` ).
- **VS-Code / PyCharm / PowerShell** (Windows) or a compatible terminal.

---
## Features
- **Remote Deployment (`-c V-Server`):** Runs `Docker-compose.yaml` locally against the remote VM Docker daemon over SSH—no manual file transfers required.
- **Memory-Optimized (`2G` + Aikar's Flags):** Tuned especially for a VM with less than ~3GB free RAM alongside existing containers.
- **Plugin-Ready MariaDB (`mc_db`):** Provides an isolated relational database on `internal_network` for server plugins.
- **(`.gitignore` & `.dockerignore`):** Keeps `.jar` and `.env` secrets out of Git and Docker contexts.
---
## Quickstart
Follow these steps to launch the server (see **[docs/01_Setup.md](./docs/01_Setup.md)** for full details):

---
1. **Clone the repository** locally and open it in PyCharm or PowerShell.
```powershell
git clone <YOUR_REPOSITORY_URL>
cd MC_Mod_DevSecOps
Copy-Item example.env .env
```
---
2. **Generate `.gitignore`**.
```
.env
*.env
!example.env
server.properties
backup_mc_data/
world/
logs/
*.jar
functions/
.idea/
.venv/
__pycache__/
*.pyc
.DS_Store
Thumbs.db
```
---
3. **Create `.dockerignore`** to exclude `.venv`, `.git`, `.env`, `docs`, .
```dockerignore
.git
.gitignore
.dockerignore
.idea
.venv
.env
backup_mc_data
docs
*.md
*.ps1
server.properties
```
---
4. **Download the official** [minecraft_server.26.4](https://www.minecraft.net/de-de/download/server)
---
5. **Copy `example.env` to `.env`** in the root directory and configure `MEMORY=2G`, `EULA=TRUE`, and database passwords.
```env
MC_EULA=true
MC_MEMORY=2G
MC_MAX_PLAYERS=1
MC_MOTD=Your-Mod-Name
```
---
6. **Open TCP port `8888`** in the VM ufw firewall .
```bash
sudo ufw allow 8888/tcp
sudo ufw status
```
---
7. **Deploy the stack** from PowerShell: 
```powerShell
docker -c V-Server compose -f Docker-compose.yaml up -d --build
```
---
8. **Verify Startup & Connect**
Check the container status, watch the startup logs until and test reachability:
```
docker -c V-Server compose ps
```
```
docker -c V-Server compose logs mc-server
```
to verify if the connection is established you can use the script from https://github.com/py-mine/mcstatus 
```
pip install mcstatus 
```
```
python -m mcstatus YourIP:8888
```

9. **change the server.properties** as you wish for your own MOD.

copy the server.properties to your Top level and open it.
```
docker -c V-Server compose cp mc-server:/data/server.properties .\server.properties
```

10. **start the script** [change.ps1](./docs/02_Usage.md/#4-change-your-serverproperties) from the top level directory 
follow the steps mentioned in the 02_Usage.md.
---
## Usage
Docker Context is reachable and executed from PowerShell using your `-c V-Server` flag:

change in your directory

```powershell
# Check status of 'minecraft' 
docker -c V-Server compose ps

# Stream live Minecraft server logs
docker -c V-Server compose logs -f mc-server
```

For live console access (`/op`, `/whitelist`), world backups see **[docs/02_Usage.md](./docs/02_Usage.md)**. For full command tables, see **[docs/03_Commands.md](./docs/03_Commands.md)**.

---
## Additional Documentation
- **[01_Setup.md](docs/01_Setup.md)** – Installation guide, `.env` template, `Docker-compose.yaml`, and firewall rules.
- **[02_Usage.md](./docs/02_Usage.md)** – Live console access, world/database backups, updates, and crash recovery tests.
- **[03_Commands.md](./docs/03_Commands.md)** – Tabular reference for PowerShell (`-c V-Server`) and Linux UFW commands.
- **[04_Checklist.md](./docs/04_Checklist.md)** – Developer-Academie Checklist 



### RAM Budgeting on a Multi-Stack VPS (2.9 GB Free RAM)
Java Virtual Machines (JVMs) allocate heap memory (`MEMORY: 2G`) plus native metaspace, thread stacks, and overhead (~300–500 MB). On a host with **2.9 GB free RAM** :


## References & Knowledge Sources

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




