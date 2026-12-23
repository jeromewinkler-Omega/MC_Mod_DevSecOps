# Base Image
FROM eclipse-temurin:25-jre-alpine

#create Workdirectory in container
WORKDIR /app
#copy the minecraft Java edition from given website
COPY server.jar /app/server.jar

#RUN LATEST_URL=$(curl -s https://mojang.com | jq -r '.latest.release as $v | .versions[] | select(.id == $v) | .url') \
 #    && SERVER_JAR_URL=$(curl -s "$LATEST_URL" | jq -r '.downloads.server.url') \
 #    && curl -o /app/server.jar "$SERVER_JAR_URL"

#copy Entrypoint conditions and and give allowance
COPY entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh

WORKDIR /data
EXPOSE 25565

ENTRYPOINT ["/app/entrypoint.sh"]