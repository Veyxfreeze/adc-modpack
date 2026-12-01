#!/usr/bin/env bash
# Script de mise a jour du serveur Minecraft Another Dungeon Crawler (Debian 13)
# Usage :
#   sudo adc-update                 # Arrete le service, sauvegarde mods/, synchro packwiz (-s server), redemarre
#   sudo adc-update --clean         # Vide mods/ (apres backup) avant la synchro
#   sudo adc-update --no-restart    # Synchronise les mods sans toucher au service systemd
#   sudo adc-update --rollback      # Restaure la derniere sauvegarde de mods/

set -euo pipefail

SERVER_DIR="${SERVER_DIR:-/opt/minecraft}"
SERVICE_NAME="${SERVICE_NAME:-minecraft}"
PACK_URL="${PACK_URL:-https://raw.githubusercontent.com/Veyxfreeze/adc-modpack/main/pack.toml}"
BOOTSTRAP_URL="https://github.com/packwiz/packwiz-installer-bootstrap/releases/latest/download/packwiz-installer-bootstrap.jar"
JAVA_BIN="${JAVA_BIN:-java}"
KEEP_BACKUPS="${KEEP_BACKUPS:-5}"

# Fichier de config local optionnel (non ecrase si tu mets a jour ce script)
if [[ -f "$SERVER_DIR/adc-update.conf" ]]; then
    # shellcheck disable=SC1091
    source "$SERVER_DIR/adc-update.conf"
fi

CLEAN_MODS=0
NO_RESTART=0
ROLLBACK=0

for arg in "$@"; do
    case "$arg" in
        --clean) CLEAN_MODS=1 ;;
        --no-restart) NO_RESTART=1 ;;
        --rollback) ROLLBACK=1 ;;
        -h|--help)
            sed -n '2,8p' "$0"
            exit 0
            ;;
        *)
            echo "Option inconnue : $arg" >&2
            exit 1
            ;;
    esac
done

if [[ ! -d "$SERVER_DIR" ]]; then
    echo "Erreur : dossier serveur introuvable : $SERVER_DIR" >&2
    exit 1
fi

OWNER="$(stat -c '%U' "$SERVER_DIR")"
GROUP="$(stat -c '%G' "$SERVER_DIR")"
BACKUP_ROOT="$SERVER_DIR/backups"
BOOTSTRAP_JAR="$SERVER_DIR/packwiz-installer-bootstrap.jar"

service_exists() {
    systemctl list-unit-files "${SERVICE_NAME}.service" --no-legend 2>/dev/null | grep -q "^${SERVICE_NAME}\.service"
}

stop_service() {
    if (( NO_RESTART )); then return; fi
    if service_exists; then
        if systemctl is-active --quiet "$SERVICE_NAME"; then
            echo "==> Arret du service ${SERVICE_NAME}..."
            systemctl stop "$SERVICE_NAME"
        else
            echo "==> Service ${SERVICE_NAME} deja arrete."
        fi
    else
        echo "ATTENTION : service systemd '${SERVICE_NAME}.service' introuvable."
        echo "  Cree $SERVER_DIR/adc-update.conf avec : SERVICE_NAME=\"nom_de_ton_service\""
    fi
}

start_service() {
    if (( NO_RESTART )); then return; fi
    if service_exists; then
        echo "==> Redemarrage du service ${SERVICE_NAME}..."
        systemctl start "$SERVICE_NAME"
        sleep 2
        if systemctl is-active --quiet "$SERVICE_NAME"; then
            echo "==> Service ${SERVICE_NAME} actif ! Logs : journalctl -u ${SERVICE_NAME} -f"
        else
            echo "ERREUR : ${SERVICE_NAME} n'a pas demarre. Verifie : journalctl -u ${SERVICE_NAME} -n 50 --no-pager" >&2
            exit 1
        fi
    fi
}

if (( ROLLBACK )); then
    LATEST="$(find "$BACKUP_ROOT" -maxdepth 1 -mindepth 1 -type d -name 'mods-*' 2>/dev/null | sort | tail -n 1 || true)"
    if [[ -z "$LATEST" ]]; then
        echo "Erreur : aucune sauvegarde trouvee dans $BACKUP_ROOT" >&2
        exit 1
    fi
    stop_service
    echo "==> Restauration de $LATEST -> $SERVER_DIR/mods ..."
    rm -rf "$SERVER_DIR/mods"
    cp -a "$LATEST/mods" "$SERVER_DIR/mods"
    if [[ -f "$LATEST/packwiz.json" ]]; then
        cp -a "$LATEST/packwiz.json" "$SERVER_DIR/packwiz.json"
    fi
    chown -R "$OWNER:$GROUP" "$SERVER_DIR/mods" "$SERVER_DIR/packwiz.json" 2>/dev/null || true
    start_service
    echo "==> Rollback termine."
    exit 0
fi

# Verification Java
if ! command -v "$JAVA_BIN" >/dev/null 2>&1; then
    echo "Erreur : '$JAVA_BIN' introuvable dans le PATH." >&2
    exit 1
fi
JAVA_MAJOR="$("$JAVA_BIN" -version 2>&1 | head -n 1 | sed -E 's/.*"([0-9]+).*/\1/')"
if [[ "$JAVA_MAJOR" =~ ^[0-9]+$ ]] && (( JAVA_MAJOR < 25 )); then
    echo "ATTENTION : Java $JAVA_MAJOR detecte (Minecraft 26.3 / NeoForge 26.3 requiert Java 25)." >&2
fi

# Telechargement de packwiz-installer-bootstrap.jar si absent
if [[ ! -s "$BOOTSTRAP_JAR" ]]; then
    echo "==> Telechargement de packwiz-installer-bootstrap.jar..."
    curl -fsSL "$BOOTSTRAP_URL" -o "$BOOTSTRAP_JAR"
fi

stop_service

# Sauvegarde des mods actuels
mkdir -p "$BACKUP_ROOT" "$SERVER_DIR/mods"
STAMP="$(date +%Y%m%d-%H%M%S)"
SNAP="$BACKUP_ROOT/mods-$STAMP"
mkdir -p "$SNAP"
cp -a "$SERVER_DIR/mods" "$SNAP/mods"
if [[ -f "$SERVER_DIR/packwiz.json" ]]; then
    cp -a "$SERVER_DIR/packwiz.json" "$SNAP/packwiz.json"
fi
echo "==> Sauvegarde creee : $SNAP"

# Nettoyage des anciens backups (garde les KEEP_BACKUPS plus recents)
mapfile -t OLD_BACKUPS < <(find "$BACKUP_ROOT" -maxdepth 1 -mindepth 1 -type d -name 'mods-*' | sort | head -n "-$KEEP_BACKUPS" 2>/dev/null || true)
for old in "${OLD_BACKUPS[@]}"; do
    rm -rf "$old"
done

# Premier passage (pas encore de packwiz.json) ou --clean : on repart d'un mods/ propre
# pour eviter les doublons d'anciens jars ADC ou d'anciens mods client-only.
if [[ ! -f "$SERVER_DIR/packwiz.json" ]] || (( CLEAN_MODS )); then
    echo "==> Nettoyage de $SERVER_DIR/mods avant synchro packwiz (sauvegarde conservee dans $SNAP)..."
    rm -rf "$SERVER_DIR/mods"/*
    rm -f "$SERVER_DIR/packwiz.json"
fi

echo "==> Synchronisation packwiz (mode serveur : both + server)..."
(
    cd "$SERVER_DIR"
    "$JAVA_BIN" -jar "$BOOTSTRAP_JAR" -g -s server "$PACK_URL"
)

chown -R "$OWNER:$GROUP" "$SERVER_DIR/mods" "$SERVER_DIR/packwiz.json" "$BOOTSTRAP_JAR" "$BACKUP_ROOT" 2>/dev/null || true

MOD_COUNT="$(find "$SERVER_DIR/mods" -maxdepth 1 -type f -name '*.jar' | wc -l)"
echo "==> $MOD_COUNT mods serveur installes dans $SERVER_DIR/mods."

start_service
