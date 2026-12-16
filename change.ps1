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