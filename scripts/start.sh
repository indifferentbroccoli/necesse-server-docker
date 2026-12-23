#!/bin/bash
source /home/steam/server/functions.sh

cd "$SERVER_DIR" || exit

args=(
    -XX:+UnlockExperimentalVMOptions
    -XX:+UseG1GC
    -XX:+ExplicitGCInvokesConcurrent
    -XX:G1NewSizePercent=20
    -XX:G1ReservePercent=20
    -XX:MaxGCPauseMillis=50
    -XX:G1HeapRegionSize=32M
    -jar Server.jar
    -nogui
    -datadir "$DATA_DIR"
    -world "${WORLD_NAME:-myworld}"
)

[[ -n "${BIND_IP:-}" ]] && args+=(-ip "${BIND_IP}")
[[ "${IGNORE_SEASONS:-false}" = "true" ]] && args+=(-ignoreseasons)

#Settings that can also be set in a cfg
[[ -n "${PORT:-}" ]] && args+=(-port "${PORT}")
[[ -n "${MAX_PLAYERS:-}" ]] && args+=(-slots "${MAX_PLAYERS}")
[[ -n "${SERVER_PASS:-}" ]] && args+=(-password "${SERVER_PASS}")
[[ -n "${SERVER_MOTD:-}" ]] && args+=(-motd "${SERVER_MOTD}")
[[ -n "${SERVER_OWNER:-}" ]] && args+=(-owner "${SERVER_OWNER}")
[[ "${PAUSE_EMPTY:-}" = "false" ]] && args+=(-pausewhenempty 0)
[[ "${CLIENT_POWER:-}" = "false" ]] && args+=(-giveclientspower 0)

LogAction "Starting Server"
exec "$SERVER_DIR/jre/bin/java" "${args[@]}"