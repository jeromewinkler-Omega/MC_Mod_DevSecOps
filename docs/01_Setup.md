---
sidebar_position: 2
---
# 01 – Installation & Setup Guide

## 1. Repository Hygiene (`.gitignore` & `.dockerignore`)
When initialized in PyCharm, `.venv/` and `main.py` exist locally. Exclude them from version control and Docker contexts:

1. **Create `.gitignore`:** Generate via [gitignore.io](https://toptal.com) using presets `Python`, `PyCharm`, `Docker`, and `dotenv`. Ensure `.env` is listed.
2. **Create `.dockerignore`:**
```text
.venv
.git
.gitignore
.idea
__pycache__
docs
static
main.py
*.md
```

## 2. Environment Variables (`.env`)
Create a `.env` file in the root directory. Docker Compose interpolates these variables into `Docker-compose.yaml`:

```env
# Minecraft Server Configuration
MC_EULA=TRUE
MC_TYPE=PAPER
MC_VERSION=LATEST
MC_MEMORY=2G
MC_MAX_PLAYERS=20
MC_DIFFICULTY=normal
MC_MOTD=DevSecOps PaperMC Server

# MariaDB Plugin Database (Container: mc_db)
MC_DB_ROOT_PASSWORD=ChangeMeStrongRootPassword!
MC_DB_NAME=minecraft_plugins
MC_DB_USER=mc_user
MC_DB_PASSWORD=ChangeMeStrongDbPassword!
```

> **RAM Sizing Note:** On a VPS with **2.9 GB free RAM**, keep `MC_MEMORY=2G`. Java consumes ~300–500 MB of overhead outside the heap, leaving a safe buffer for `mc_db` and the host OS.

## 3. Remote Deployment via Docker Context (`V-Server`)
**Copying `Docker-compose.yaml` or `.env` to the VPS is not necessary.**
Using your existing `V-Server` Docker Context, Docker Compose reads your local files and deploys directly to the remote Docker Engine over SSH.

1. **Verify the existing context** (create only if not yet configured):
```powershell
docker context ls
# If missing: docker context create V-Server --docker "host=ssh://root@<V_SERVER_IP>"
```
2. **Ensure the shared internal network exists** on the VPS:
```powershell
docker -c V-Server network ls
# If missing: docker --context V-Server network create internal_network
```

## 4. Docker-compose.yaml Configuration
Unique container names (`minecraft` and `mc_db`) and port `8888` prevent conflicts with existing stacks (e.g., `wordpress`, `db`, `baby-tools-world`):

```yaml
name: mc-server                                       # name to start the docker compose via --context

services:
  mc_db:                                              # name of the Service
    image: mariadb:11.8                               # image of the Db you want to use check which is stable
    container_name: mc_db
    restart: unless-stopped                           # restarts after error until it is stopped or is shutdown
    environment:
      MARIADB_ROOT_PASSWORD: ${MC_DB_ROOT_PASSWORD}   # declaring .env variables
      MARIADB_DATABASE: ${MC_DB_NAME}
      MARIADB_USER: ${MC_DB_USER}
      MARIADB_PASSWORD: ${MC_DB_PASSWORD}
    volumes:
      - mc_db_daten:/var/lib/mysql                    # creating a volume to store your changes on the server
    networks:
      - internal_network                              # creating internal network so the container kann communicate which each other

  mc-server:                                          # 2. service which builds the container from the dockerfile
    build: .                                          # builds the image from the dockerfile
    container_name: mc-server                         # container name
    restart: unless-stopped                           # restarts after error until it is stopped or is shutdown
    tty: true                                         # creates a virtual environment to keep container alive flag -t for interactive Terminal
    stdin_open: true                                  # sdtin_open stands for the standard input chanel Flag -i  (--interactive) for docker run.
    ports:
      - "8888:25565"                                  # inner standard port for minecraft(25565) gets exposed on 8888 by 8888:25565. so the minecraft server is reachable at server-ip:8888 if you want another port to reach, change 8888 and allow in your firewall by sudo ufw allow xxxx
    environment:
      MC_EULA: ${MC_EULA}                             # by setting this variable you agree to the privacy policy and terms of use from Mojang & Microsoft the details in README.md
      MC_MEMORY: ${MC_MEMORY}                         # setting the memory capacity for the db
      MC_DIFFICULTY: ${MC_DIFFICULTY}                 # setting the difficulty
      MC_MAX_PLAYERS: ${MC_MAX_PLAYERS}               # setting the amount of players
      MC_MOTD: ${MC_MOTD}                             # setting Mod name
      MC_WHITELIST: ${MC_WHITELIST}                   # allows whitelisted players to join
    volumes:
      - mc_daten:/data                                # game play datas
    depends_on:
      - mc_db                                         # served by the implemented db , see above
    networks:
      - internal_network                              # links to the internal network

volumes:                                              # describes which volumes needs to communicate with each other
  mc_db_daten:
    driver: local
  mc_daten:
    driver: local

networks:                                             # enables the internal link
  internal_network:
    external: true
  
  
```

1. Start the stack from PowerShell:
```powershell
docker -c V-Server compose up -d
```
when you are not in the directory, use:

```powershell 
docker -c V-Server compose up mc-server
```
if you changed somthing in the server.properties use:
```powershell
docker -c V-Server compose up -d --build --remove-orphans 
```


2. Check status of 'minecraft' and 'mc_db'

```powershell
docker -c V-Server compose ps -a
```

3. Stream live Minecraft server logs
```powershell
docker -c V-Server compose logs -f mc-server
```



## 5. Firewall Configuration
open port `8888/tcp` directly in UFW on the VPS:

```bash
sudo ufw allow 8888/tcp
sudo ufw status
```
check if everything works 

```
python -m mcstatus yourIP:8888
```

