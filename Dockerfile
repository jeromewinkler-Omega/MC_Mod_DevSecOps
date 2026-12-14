# Base Image
FROM eclipse-temurin:25-jre-alpine

#create Workdirectory in container
WORKDIR /app
#copy the minecraft Java edition from given website
COPY server.jar /app/server.jar
#copy Entrypoint conditions and and give allowance
COPY entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh

WORKDIR /data
EXPOSE 25565

ENTRYPOINT ["/app/entrypoint.sh"]