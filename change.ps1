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