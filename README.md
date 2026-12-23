<!-- markdownlint-disable-next-line -->
![marketing_assets_banner](https://github.com/user-attachments/assets/b8b4ae5c-06bb-46a7-8d94-903a04595036)
[![GitHub License](https://img.shields.io/github/license/indifferentbroccoli/necesse-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/necesse-server-docker/blob/main/LICENSE)
[![GitHub Release](https://img.shields.io/github/v/release/indifferentbroccoli/necesse-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/necesse-server-docker/releases)
[![GitHub Repo stars](https://img.shields.io/github/stars/indifferentbroccoli/necesse-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/necesse-server-docker)
[![Discord](https://img.shields.io/discord/798321161082896395?style=for-the-badge&label=Discord&labelColor=5865F2&color=6aa84f)](https://discord.gg/indifferentbroccoli)
[![Docker Pulls](https://img.shields.io/docker/pulls/indifferentbroccoli/necesse-server-docker?style=for-the-badge&color=6aa84f)](https://hub.docker.com/r/indifferentbroccoli/necesse-server-docker)

Game server hosting

Fast RAM, high-speed internet

Eat lag for breakfast

[Try our Necesse server hosting free for 2 days!](https://indifferentbroccoli.com/necesse-server-hosting)

## Necesse Dedicated Server Docker

A Docker container for running a Necesse dedicated server. Server files are downloaded with [DepotDownloader](https://github.com/SteamRE/DepotDownloader), mods are downloaded from [Steam Workshop](https://steamcommunity.com/app/1169040/workshop/).

## Server Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| CPU      | 2cores  | 6+cores     |
| RAM      | 4GB     | 8+GB        |
| Storage  | 5GB     | 10+GB       |

## How to use

Copy the .env.example file to a new file called .env. Then use either `docker compose` or `docker run`

> [!IMPORTANT]
> The server runs as user and group 1000, not root. The folder you mount must be owned by that user, for example `sudo chown -R 1000:1000 ./necesse`.
> To use a different id, set `user: "1001:1001"` in docker compose or `--user 1001:1001` with docker run, and give your folder to that id instead.

### Docker compose

```yaml
services:
  necesse:
    platform: linux/amd64
    image: indifferentbroccoli/necesse-server-docker
    stdin_open: true
    tty: true
    restart: unless-stopped
    container_name: necesse
    stop_grace_period: 45s
    ports:
      - 14159:14159/udp
    env_file:
      - .env
    volumes:
      - ./necesse:/home/steam/necesse
```

Then run:

```bash
docker compose up -d
```

### Docker Run

```bash
docker run -dit \
    --restart unless-stopped \
    --name necesse \
    --stop-timeout 45 \
    -p 14159:14159/udp \
    --env-file .env \
    -v ./necesse:/home/steam/necesse \
    indifferentbroccoli/necesse-server-docker
```

## Environment Variables

| Variable             | Default | Info                                                                                              |
|----------------------|---------|---------------------------------------------------------------------------------------------------|
| WORLD_NAME           | myworld | Name of the world to load. A new name creates a new world.                                        |
| SERVER_OWNER         |         | Player name that gets owner permissions. Anyone joining with this name gets them.                 |
| SERVER_PASS          |         | Password required to join.                                                                        |
| SERVER_MOTD          |         | Message shown to players when they join.                                                          |
| MAX_PLAYERS          |         | Maximum number of players (1-250).                                                                |
| PAUSE_EMPTY          | false   | Pauses the world when no players are online if true.                                              |
| CLIENT_POWER         | false   | Gives clients more control over hits and position if true. Smoother, but easier to cheat.         |
| IGNORE_SEASONS       | false   | Disables seasonal content if true.                                                                |
| PORT                 |         | UDP port the server listens on. If changed, update the published port to match.                   |
| BIND_IP              |         | Overrides the IP the server binds to. Leave blank unless using host networking.                   |
| UPDATE_ON_START      | false   | Updates the game files on restart if true.                                                        |
| UPDATE_MODS_ON_START | false   | Updates the mod files on restart if true.                                                         |
| STEAM_MODS           |         | Every player needs the same mods and versions. Workshop IDs, separated by ;                       |
| BACKUPS_TO_KEEP      | 5       | Number of old backups to keep.                                                                    |

## Server Settings

Settings can be edited in the config files directly in `./necesse/server-data/cfg`, however if they're set in the .env it will overwrite the config file. 

> [!WARNING]
> The server _must_ be stopped to edit any config files as they'll be overwritten on server shutdown. 

## Mods

Workshop mods added to `STEAM_MODS` will automatically download and load on start, once downloaded they will not update/download again unless `UPDATE_MODS_ON_START` is set to true. Mods IDs removed from .env will be automatically removed from the server. 

Mods can still be added/removed manually to the server in `./necesse/server-data/mods/`.

If you remove a Workshop mod manually and its ID is still in the .env it will be redownloaded on next restart. 

> [!WARNING]
> You should explicitly declare mod dependencies, they will not download automatically.

## Backups

Automated backups are created on start using tar and saved to ./necesse/backups.

## Port Forwarding

Forward the following ports to your server:

* `14159/udp` - Game port

## Support

For issues and questions:
* GitHub Issues: [Report an issue](https://github.com/indifferentbroccoli/necesse-server-docker/issues)
* Game Server Hosting: [indifferentbroccoli.com](https://indifferentbroccoli.com)
