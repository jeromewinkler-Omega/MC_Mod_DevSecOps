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