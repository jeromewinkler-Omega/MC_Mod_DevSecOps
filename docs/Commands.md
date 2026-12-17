---
sidebar_position: 3
---
# 03 – Command Reference

## PowerShell Commands (Local Management via `-c V-Server`)

| Action | Command |
| :--- | :--- |
| **Start mc-server** | `docker -c V-Server compose up -d` |
| **Stop mc-server(keep world & DB)** | `docker -c V-Server compose down` |
| **Stop & delete volumes** | `docker -c V-Server compose down -v` |
| **Check project containers** | `docker -c V-Server compose ps` |
| **Check all containers on VM** | `docker -c V-Server ps -a` |
| **Stop single container** | `docker -c V-Server stop mc-server` |
| **Start container** | `docker -c V-Server start mc-server` |
| **Builds container new after changes***| `docker -c V-Server compose up -d --build --remove-orphans` |
| **Restart single container** | `docker -c V-Server restart mc-server` |
| **Watch live logs** | `docker -c V-Server logs -f mc-server` |
| **Monitor live RAM/CPU usage** | `docker -c V-Server stats mc-server` |
| **MineCraft Status via mcstatus**| `python -m mcstatus ServerIP:Port`|
| **Connecting Pycharm consol with Live consol**| `docker -c V-Server compose attach mc-server` |
| **Inspect running processes inside container**| `docker -c V-Server compose exec mc-server ps aux`|
| **copy server.properties to local directory**| `docker -c V-Server compose cp mc-server:/data/server.properties ./server.properties`|
| **restart server**| `docker -c V-Server compose restart mc-server`|
| **create function for Operator && White-list**| `docker -c V-Server compose exec mc-server sh -c "echo '--- OPS ---' && cat /data/ops.json && echo '--- WHITELIST ---' && cat /data/whitelist.json"`|

## Linux VPS Commands (Firewall & Resource Monitoring via SSH)

| Action | Command | Purpose |
| :--- | :--- | :--- |
| **Check which package are installed**| `apt list --installed` | lists all installed packages |
| **Open Minecraft port** | `sudo ufw allow 8888/tcp` | Allows external Minecraft Java clients to connect. |
| **Close Minecraft port** | `sudo ufw delete allow 8888/tcp` | Closes external Minecraft Java clients to connect. |
| **Check firewall rules** | `sudo ufw status` | Verifies active port rules on the VPS. |
| **Check host free RAM** | `free -h` | Confirms available system memory before adjusting `MC_MEMORY`. |
| **Container-files & logs**| `sudo ls -la /var/lib/docker/containers/`| Shows existing container and their logs|
| **Persistant world data**| `sudo ls -la /var/lib/docker/volumes/mc-server_mc_daten/_data`| Shows saved world data| 
|**create function for Operator && White-list**|`MSYS_NO_PATHCONV=1 docker -c V-Server compose exec mc-server sh -c "echo '--- OPS ---' && cat /data/ops.json && echo '--- WHITELIST ---' && cat /data/whitelist.json"
`|
