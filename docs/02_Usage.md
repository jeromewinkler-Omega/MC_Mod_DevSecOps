---
sidebar_position: 2
---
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



## 2. Optional: Local PowerShell Shortcuts (`$PROFILE`)
For faster daily administration from Windows without typing full Docker commands, add these helper functions to your local PowerShell profile (`notepad $PROFILE`) and reload it with `. $PROFILE`:

```powershell
\$MC_HOST = "<V_SERVER_IP>:8888"

function mc-console   { docker -c V-Server attach mc-server }
function mc-logs      { docker -c V-Server logs -f --tail=30 mc-server }
function mc-restart   { docker -c V-Server restart mc-server }
function mc-op        { docker -c V-Server exec mc-server cat /data/ops.json }
function mc-whitelist { docker -c V-Server exec mc-server cat /data/whitelist.json }
function mc-props     { docker -c V-Server exec mc-server cat /data/server.properties }

```
### Here is the overview of what each of the six PowerShell functions does for your Minecraft server administration:
1.  mc-console: <br />Connects your PowerShell window directly to the live server console so you can type in-game commands like /op, /say, or /whitelist add. <br /><br />

2.  **mc-logs:** <br />Displays the last 30 lines of the server log and updates the stream live (-f). This is ideal for quickly checking who is joining, spotting errors, or monitoring server startup progress (press Ctrl + C to exit the log view).<br /><br />

3.  **mc-restart:** <br />Restarts the entire Minecraft Docker container, which is useful for applying configuration changes or refreshing the server after long uptimes.
<br /><br />
4.  **mc-op:** <br />Prints the contents of the ops.json file directly into your terminal so you can immediately see which players have Operator (admin) privileges.
<br /><br />
5.  **mc-whitelist:** <br />Outputs the whitelist.json file to show a list of all players currently approved to join the server on your whitelist.
<br /><br />
6.  **mc-props:** <br />Displays the full contents of the server.properties file, letting you quickly check core server settings (like game mode, difficulty, max players, or MOTD) without needing to SSH into the host machine.


## 3. Rebuilding & Updating the Server Image
Because this setup builds the Minecraft server image from your local `Dockerfile` (`build: .`), rebuild the image after updating the server `.jar` version or startup script:

```powershell
docker -c V-Server compose up -d --build
```
*(Note: Do **not** use `docker compose down -v` when updating, as the `-v` flag deletes your persistent `mc_data`.

## 4. change your server.properties
1. **User Input:** Prompts you for the exact string you want to replace (e.g., `difficulty=easy`) and the new target value (e.g., `difficulty=hard`).
2. **In-Place Edit:** Connects to the remote Docker context (`V-Server`) and uses `sed` inside the `mc-server` container to overwrite the matching line in `/data/server.properties`.
3. **Verification:** Runs `grep` on the configuration file to output the updated line in your console, confirming the change was applied.
4. **Optional Restart:** Asks if you want to immediately restart the `mc-server` container so the new settings take effect. 
   * Typing `y` restarts the container right away.
   * Any other input skips the restart (changes will apply on the next manual restart).
5. **Local Backup:** Downloads a copy of the updated `server.properties` file from the container into your current local working directory (`.\server.properties`).

```
$from = Read-Host "What do you want to change? from: (e.g. difficulty=easy)"
$into  = Read-Host "into ? (e.g. difficulty=hard)"

docker -c V-Server exec mc-server sed -i "s|${from}|${into}|" /data/server.properties

# Check changed line
docker -c V-Server exec mc-server grep -F "${into}" /data/server.properties

# changes will put in place after next restart
$restart = Read-Host "do you want to restart the mc-server? (y/n)"
if ($restart -eq "y") {
    docker -c V-Server restart mc-server
}else{
Write-Host "no restart, changes will be applicable after next restart"
}

docker -c V-Server cp mc-server:/data/server.properties .\server.properties
```



## 5. Verifying Self-Healing (`restart: unless-stopped`)
To confirm both containers recover automatically from runtime crashes while preserving world and database volumes:

1. **Trigger a graceful shutdown inside `mc-server` (`SIGTERM` to Java PID 1):**
```powershell
docker -c V-Server exec mc-server kill -15 1
```
   
2. **Verify recovery after ~5–10 seconds:**
```powershell
docker -c V-Server inspect -f "{{.Name}} -> Status: {{.State.Status}} | Restarts: {{.RestartCount}}" mc-server 
```
   
   *(Expected result: the containers report `Status: running` and `Restarts: >=1 ` 

