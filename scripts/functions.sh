#!/bin/bash

LogInfo()    { printf '%s\n' "$1"; }
LogWarn()    { printf '\033[1;33m%s\033[0m\n' "$1"; }
LogError()   { printf '\033[1;31m%s\033[0m\n' "$1"; }
LogSuccess() { printf '\033[1;32m%s\033[0m\n' "$1"; }
LogAction()  { printf '\033[1;36m==== %s ====\033[0m\n' "$1"; }

check_server_folder_permissions() {
    if [ -n "$(find $BASE_DIR ! -type l ! -writable -print -quit 2>/dev/null)" ]; then
        LogError "Folder $GAME_NAME is not writable by user $(id -u):$(id -g)"
        LogError "Give the folder you mounted to that user, e.g. sudo chown -R $(id -u):$(id -g) ./$GAME_NAME"
        exit 1
    fi
}

do_create_directories() {
    LogAction "Create Server Directories"
    mkdir -p "$SERVER_DIR" "$BACKUP_DIR" "$DATA_DIR" "$WORKSHOP_DIR"
}

is_server_installed() {
    [ -f "$SERVER_DIR/Server.jar" ]
}

do_install_server() {
    LogAction "Installing server"

    local app_id=1169370

    local args=(
        -os linux
        -osarch 64
        -dir "${SERVER_DIR}"
        -app "${app_id}"
        -validate
    )

    LogInfo "Depot Downloader Args: ${args[*]}"

    if ! /depotdownloader/DepotDownloader "${args[@]}"; then
        LogError "Server install failed"
        return 1
    fi

    chmod +x "$SERVER_DIR/jre/bin/java"

    LogSuccess "Server installed"
}

install_or_update_server() {
    if [ "${UPDATE_ON_START:-false}" = "true" ] || ! is_server_installed; then
        if ! do_install_server; then
            is_server_installed || exit 1
            LogWarn "Update failed, starting the installed version"
        fi
    else
        LogWarn "UPDATE_ON_START is false, skipping server update"
    fi
}

do_download_steam_mods() {
    local args=(
        +@sSteamCmdForcePlatformType linux
        +force_install_dir "$WORKSHOP_DIR"
        +login anonymous
    )

    local id
    local download_count=0
    for id in "${ids[@]}"; do
        if [[ ! -d "$workshop_content_dir/$id" || "${UPDATE_MODS_ON_START:-false}" = "true" ]]; then
            args+=(+workshop_download_item "$client_id" "$id" validate)
            (( download_count += 1 ))
        fi
    done

    if (( download_count > 0 )); then
        LogAction "SteamCMD: Downloading mods: ${ids[*]}"
        /home/steam/steamcmd/steamcmd.sh "${args[@]}" +quit || LogError "SteamCMD: Workshop mod download failed."
    fi
}

do_link_steam_mods() {
    if [[ -d "$workshop_content_dir" ]]; then
        find "$workshop_content_dir" -mindepth 2 -name '*.jar' -exec ln -sf -t "$mods_dir" {} +
    fi
}

do_sync_steam_mods() {
    local id dir
    for dir in "$workshop_content_dir"/*/; do
        [[ -d "$dir" ]] || continue
        id="$(basename "$dir")"
        [[ " ${ids[*]} " == *" $id "* ]] && continue
        LogInfo "Removing unlisted steam mod $id"
        rm -rf -- "$dir"
    done
}

handle_steam_mods() {
    local client_id=1169040
    local workshop_content_dir="$WORKSHOP_DIR/steamapps/workshop/content/$client_id"
    local mods_dir="$DATA_DIR/mods"
    local ids=()
    read -ra ids <<< "${STEAM_MODS//;/ }"

    mkdir -p "$mods_dir"
    find "$mods_dir" -maxdepth 1 -type l -delete

    if (( ${#ids[@]} == 0 )); then
        LogInfo "No Steam mods configured"
    else
        do_download_steam_mods
    fi

    do_sync_steam_mods
    do_link_steam_mods
}

backup_saves() {
    LogAction "Starting Backup"
    local num_backups=${BACKUPS_TO_KEEP:-5}

    local name="backup-$(date +%Y%m%d-%H%M%S).tar.gz"
    LogInfo "Backing up all files in $DATA_DIR"
    
    if tar -czf "$BACKUP_DIR/$name.tmp" -C "$DATA_DIR" .; then
        mv "$BACKUP_DIR/$name.tmp" "$BACKUP_DIR/$name"
    else
        rm -f "$BACKUP_DIR/$name.tmp"
        LogError "Backup Failed" >&2
        return 1
    fi

    ls -1t "$BACKUP_DIR"/backup-*.tar.gz 2>/dev/null \
        | tail -n +$((num_backups + 1)) | xargs -r rm -f
}