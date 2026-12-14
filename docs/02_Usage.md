# 02 – Usage & Daily Operations

This guide covers connecting to the server, running live Minecraft console commands, backing up worlds and plugin databases, updating the server image, and verifying self-healing.

## 1. Connecting & Running Server Console Commands
- **Multiplayer Client Address:** `<V_SERVER_IP>:8888` (Minecraft Java Edition matching your built `server.jar` version).
- **Quick External Status Check (`mcstatus`):**
```powershell
python -m mcstatus <V_SERVER_IP>:8888 status
```
- **Interactive Server Console:** Attach directly to the container's standard input (`STDIN`/`STDOUT`) to run live commands like `op <PlayerName>`, `whitelist add <PlayerName>`, `whitelist on`, `list`, or `save-all` (without a leading `/`):
```powershell
docker -c V-Server attach mc-server
```

- **Inspecting Configuration & Permission Files (`exec`):**
  To view or edit files inside `/data` (such as `server.properties`, `whitelist.json`, or `ops.json`), open a shell or read them directly:
```powershell
docker -c V-Server exec mc-server cat /data/whitelist.json
docker -c V-Server exec mc-server cat /data/ops.json
```

```powershell
docker -c V-Server exec -it mc-server sh
```
> [!NOTE]  *(Note: Changes to `/data/server.properties` require `docker -c V-Server restart mc-server` to take effect.)*

## 2. Optional: Local PowerShell Shortcuts (`$PROFILE`)
For faster daily administration from Windows without typing full Docker commands, add these helper functions to your local PowerShell profile (`notepad $PROFILE`) and reload it with `. $PROFILE`:

```powershell
\$MC_HOST = "<V_SERVER_IP>:8888"

function mc-console   { docker -c V-Server attach --detach-keys="ctrl-x" mc-server }
function mc-logs      { docker -c V-Server logs -f --tail=30 mc-server }
function mc-restart   { docker -c V-Server restart mc-server }
function mc-op        { docker -c V-Server exec mc-server cat /data/ops.json }
function mc-whitelist { docker -c V-Server exec mc-server cat /data/whitelist.json }
function mc-props     { docker -c V-Server exec mc-server cat /data/server.properties }
function mc-shell     { docker -c V-Server exec -it mc-server sh }
```

## 3. Backing Up World Data & Plugin Database
Always flush world chunks to disk before creating a backup:

```powershell
# 1. Attach to the console, run "save-all", and detach with Ctrl + X
docker -c V-Server compose attach mc-server

# 2. Copy the /data directory (world, plugins/mods, server.properties) locally
docker -c V-Server compose cp mc-server:/data ./backup_mc_data

```

## 4. Rebuilding & Updating the Server Image
Because this setup builds the Minecraft server image from your local `Dockerfile` (`build: .`), rebuild the image after updating the server `.jar` version or startup script:

```powershell
docker -c V-Server compose up -d --build
```
*(Note: Do **not** use `docker compose down -v` when updating, as the `-v` flag deletes your persistent `mc_daten` and `mc_db_daten` volumes.)*

## 5. Verifying Self-Healing (`restart: unless-stopped`)
To confirm both containers recover automatically from runtime crashes while preserving world and database volumes:

1. **Trigger a graceful shutdown inside `mc-server` (`SIGTERM` to Java PID 1):**
```powershell
docker -c V-Server exec mc-server kill -15 1
```
2. **Trigger a graceful shutdown inside `mc_db` (`SIGTERM` to MariaDB PID 1):**
```powershell
docker -c V-Server exec mc_db kill -15 1
```
   
3. **Verify recovery after ~5–10 seconds:**
```powershell
docker -c V-Server inspect -f "{{.Name}} -> Status: {{.State.Status}} | Restarts: {{.RestartCount}}" mc-server mc_db
```
   
   *(Expected result: Both containers report `Status: running` and `Restarts: >=1 ` with all world blocks and database entries intact.)*
