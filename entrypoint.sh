#!/bin/sh
set -e # stops script when failure occurs and raises exit code

# hint to the eula private policy and terms from Mojang and Microsoft
cat <<EOF > /data/eula.txt
# By changing the setting below to TRUE you are indicating your agreement to our EULA (https://aka.ms).
eula=${MC_EULA}
EOF

# changing predefined server.properties
if [ ! -f /data/server.properties ]; then
  cat <<EOF > /data/server.properties
server-port=25565
difficulty=${MC_DIFFICULTY}
max-players=${MC_MAX_PLAYERS}
motd=${MC_MOTD}
white-list=${MC_WHITELIST}

EOF
fi
# executes the start of the .jar whit defined maximum virtual RAM and limits it
exec java -Xmx${MC_MEMORY} -Xms${MC_MEMORY} -jar /app/server.jar nogui