---
sidebar_position: 1
---
# 01 – Installation & Setup Guide

## 1. Repository routine  (`.gitignore` & `.dockerignore`)
When initialized in PyCharm, `.venv/` and `main.py` exist locally. Exclude them from version control and Docker contexts:

1. **Generate `.gitignore`:**  Ensure `.env`, `*.jar` are listed.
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

2. **Create `.dockerignore`:**
```text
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

## 2. Environment Variables (`.env`)
Create a `.env` file in the root directory. Docker Compose interpolates these variables into `Docker-compose.yaml`:

```env
# Minecraft Server Configuration
MC_EULA=true
MC_MEMORY=2G
MC_MAX_PLAYERS=1
MC_MOTD=DevSecOps 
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

## 4. Docker-compose.yaml Configuration
Unique container names (`mc-server` ) and port `8888` prevent conflicts with existing stacks 

```yaml
name: mc-server

services:
  mc-server:
    build: .
    container_name: mc-server
    restart: unless-stopped
    tty: true
    stdin_open: true
    ports:
      - "8888:25565"
    environment:
      MC_EULA: ${MC_EULA:-true}
      MC_MEMORY: ${MC_MEMORY:-2G}
      MC_MOTD: ${MC_MOTD}


    volumes:
      - mc_data:/data
volumes:
  mc_data:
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


2. Check status of 'minecraft'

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

