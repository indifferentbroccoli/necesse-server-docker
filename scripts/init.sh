#!/bin/bash
source /home/steam/server/functions.sh

CONSOLE=/home/steam/console

check_server_folder_permissions

cat /branding

do_create_directories

backup_saves

install_or_update_server

handle_steam_mods

rm -f "$CONSOLE"
mkfifo -m 600 "$CONSOLE"
exec 3<>"$CONSOLE" 4<&0   # 3 = server console, 4 = docker's stdin

shutdown() {
    LogAction "Stopping server, saving world"
    echo "quit" >&3
}
trap shutdown TERM INT

/home/steam/server/start.sh <&3 3>&- 4<&- &
SERVER_PID=$!

# Pass anything typed in `docker attach` to the server
cat <&4 >&3 &
RELAY_PID=$!

wait "$SERVER_PID"
EXIT_CODE=$?
while kill -0 "$SERVER_PID" 2>/dev/null; do
    wait "$SERVER_PID"
    EXIT_CODE=$?
done

kill "$RELAY_PID" 2>/dev/null
exit "$EXIT_CODE"