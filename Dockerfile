FROM mcr.microsoft.com/dotnet/sdk:10.0 AS depotdownloader

ARG DEPOT_DOWNLOADER_VERSION=3.4.0
RUN git clone --depth 1 --branch DepotDownloader_${DEPOT_DOWNLOADER_VERSION} \
      https://github.com/SteamRE/DepotDownloader.git /src

WORKDIR /src/DepotDownloader

RUN rm -f /src/global.json && \
    grep -rlE 'net9\.0' /src --include=*.csproj --include=*.props | xargs -r sed -i 's/net9\.0/net10.0/g' && \
    dotnet publish -c Release -r linux-x64 --self-contained true \
      -p:PublishSingleFile=true \
      -o /out

RUN chmod +x /out/DepotDownloader

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN dpkg --add-architecture i386 && \
    apt-get update && apt-get upgrade -y && apt-get install -y --no-install-recommends \
    ca-certificates \
    procps \
    curl \
    lib32gcc-s1 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY --from=depotdownloader /out/ /depotdownloader/

COPY branding /branding

ENV GAME_NAME=necesse

ENV HOME=/home/steam \
    BASE_DIR=/home/steam/$GAME_NAME

ENV SERVER_DIR=$BASE_DIR/server-files \
    BACKUP_DIR=$BASE_DIR/backups \
    DATA_DIR=$BASE_DIR/server-data \
    WORKSHOP_DIR=$BASE_DIR/workshop

#Create Steam user and install steamcmd for steamclient.so
RUN useradd -m -u 1000 -s /bin/bash steam \
    && mkdir -p /home/steam/steamcmd \
    && curl -fsSL https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz \
        | tar -xz -C /home/steam/steamcmd \
    && /home/steam/steamcmd/steamcmd.sh +quit \
    && chown -R steam:steam /home/steam \
    && chmod -R 777 /home/steam

#copy scripts into the image
COPY --chown=steam:steam --chmod=755 ./scripts/*.sh /home/steam/server/

USER steam

WORKDIR /home/steam/server

HEALTHCHECK --start-period=5m \
    CMD pgrep -f Server.jar > /dev/null || exit 1

ENTRYPOINT ["/home/steam/server/init.sh"]