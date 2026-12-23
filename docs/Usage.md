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
**User Input & Validation:** For existing lines you want to replace (e.g., `difficulty=hard`) and asks for the target value (e.g., `difficulty=easy`) — or allows leaving it empty to append a new entry . If the target value is empty, the script aborts immediately.
2. **Temporary Backup:** Connects to the remote Docker context (`V-Server`) and creates a temporary backup of `/data/server.properties` inside the `mc-server` container before making any modifications.
3. **Update or Append:** Checks if the specified line exists in `/data/server.properties`. If found, `sed` replaces the exact line; if not (or if the search input was left empty), `echo` appends the new setting to the end of the file.
4. **Verification:** Runs `grep` on the configuration file to output the updated or added line in your console as a preview.
5. **Confirmation & Restart (or Rollback):** Asks if you want to apply the changes and restart the `mc-server` container so the new settings take effect:
   * Typing `y` deletes the temporary backup and restarts the container immediately.
   * Any other input restores the backup to revert all changes completely and skips the restart.

Use change.ps1 for Powershell:

```powershell
$from = Read-Host "for change: (e.g. difficulty=hard), for add=<empty> "
$into  = Read-Host "into ? (e.g. difficulty=easy)"
$exist = docker -c V-Server exec mc-server grep -F "${from}" /data/server.properties

# Abort the script if $into is empty or whitespace
if ([string]::IsNullOrWhiteSpace($into)) {
    Write-Host "Abort: `into` shall not be empty."
    exit
}

# Create backup of server.properties
docker -c V-Server exec mc-server cp /data/server.properties /data/server.properties.bak

if ($exist) {
    docker -c V-Server exec mc-server sed -i "s|${from}|${into}|" /data/server.properties
}else{
    docker -c V-Server exec mc-server sh -c "echo '${into}' >> /data/server.properties"
}

# Check changed line
docker -c V-Server exec mc-server grep -F "${into}" /data/server.properties

# Changes will take effect after the next restart.
$restart = Read-Host "do you want to restart the mc-server? (y/n)"

if ($restart -eq "y") {
    #  Delete backup and restart server
    docker -c V-Server exec mc-server rm /data/server.properties.bak
    docker -c V-Server restart mc-server
} else {
    # Restore backup -> revert all changes completely
    docker -c V-Server exec mc-server mv /data/server.properties.bak /data/server.properties
    Write-Host "Aborted: no restart"
}

docker -c V-Server compose cp mc-server:/data/server.properties .\server.properties
```

Use change.sh for Linux / Mac:
```bash
#!/usr/bin/env bash

# Prevent Git Bash / MSYS2 from converting container paths (/data/...) into Windows paths (C:/Program Files/Git/data/...)
export MSYS_NO_PATHCONV=1

# Prompt for user input
read -r -p "for change: (e.g. difficulty=hard), for add=<empty> : " from
read -r -p "into ? (e.g. difficulty=easy): " into

# Abort if 'into' is empty or contains only spaces
if [[ -z "${into// /}" ]]; then
    echo "Abort: 'into' shall not be empty."
    exit 1
fi

# Create a backup of server.properties
docker -c V-Server exec mc-server cp /data/server.properties /data/server.properties.bak

# Check if 'from' is not empty AND exists in the file
if [[ -n "$from" ]] && docker -c V-Server exec mc-server grep -qF -- "$from" /data/server.properties; then
    docker -c V-Server exec mc-server sed -i "s|${from}|${into}|" /data/server.properties
else
    docker -c V-Server exec mc-server sh -c "echo '${into}' >> /data/server.properties"
fi

# Output the modified line for verification
docker -c V-Server exec mc-server grep -F -- "$into" /data/server.properties

# Prompt for server restart
read -r -p "do you want to restart the mc-server? (y/n): " restart

if [[ "$restart" == "y" || "$restart" == "Y" ]]; then
    # Delete backup and restart the server
    docker -c V-Server exec mc-server rm /data/server.properties.bak
    docker -c V-Server restart mc-server
else
    # Restore backup -> revert all changes
    docker -c V-Server exec mc-server mv /data/server.properties.bak /data/server.properties
    echo "Aborted: no restart"
fi

# Copy the current server.properties locally
docker -c V-Server compose cp mc-server:/data/server.properties ./server.properties
```

## 5. Verifying Self-Healing (`restart: unless-stopped`)
To confirm the container recovers automatically from runtime crashes while preserving world and database volumes:

1. **Trigger a graceful shutdown inside `mc-server` (`SIGTERM` to Java PID 1):**
```powershell
docker -c V-Server exec mc-server kill -15 1
```
   
2. **Verify recovery after ~5–10 seconds:**
```powershell
docker -c V-Server inspect -f "{{.Name}} -> Status: {{.State.Status}} | Restarts: {{.RestartCount}}" mc-server 
```

for Mac/Linux
```bash
MSYS_NO_PATHCONV=1 docker -c V-Server inspect -f "{{.Name}} -> Status: {{.State.Status}} | Restarts: {{.RestartCount}}" mc-server 
```
   
   *(Expected result: the containers report `Status: running` and `Restarts: >=1 ` 

