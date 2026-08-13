#!/bin/bash
#
# Резервное копирование базы данных PostgreSQL на сервер резервных копий.
#
# Использование: backup_db.sh <имя_базы> <каталог_копий> [срок_хранения_дней]
# Пример:        backup_db.sh my_wiki /backup/db 7

set -uo pipefail

BACKUP_SERVER="ubuntu@10.10.0.33"
LOG_FILE="/var/log/backup_db.log"

DB_NAME="${1:-}"
REMOTE_DIR="${2:-}"
KEEP_DAYS="${3:-7}"
ARCHIVE="/var/tmp/${DB_NAME}-$(date +%F_%H-%M).sql.gz"

log() {
  echo "$(date '+%F %T')  $*" | tee -a "$LOG_FILE"
}

die() {
  log "ОШИБКА: $*"
  exit 1
}

if [ -z "$DB_NAME" ] || [ -z "$REMOTE_DIR" ]; then
  echo "Использование: $0 <имя_базы> <каталог_копий> [срок_хранения_дней]"
  echo "Пример:        $0 my_wiki /backup/db 7"
  exit 1
fi

check_server() {
  ping -c 1 -W 2 "${BACKUP_SERVER#*@}" >/dev/null 2>&1 \
    || die "сервер резервных копий недоступен"
}

create_dump() {
  log "Создаю дамп базы $DB_NAME"
  sudo -u postgres pg_dump "$DB_NAME" | gzip > "$ARCHIVE" \
    || die "не удалось создать дамп базы $DB_NAME"
}

send_archive() {
  log "Передаю $(basename "$ARCHIVE") на сервер резервных копий"
  scp -q "$ARCHIVE" "$BACKUP_SERVER:$REMOTE_DIR/" \
    || die "не удалось передать архив на $BACKUP_SERVER"
  rm -f "$ARCHIVE"
}

rotate() {
  log "Удаляю копии старше $KEEP_DAYS дней"
  ssh "$BACKUP_SERVER" "find '$REMOTE_DIR' -name '*.sql.gz' -mtime +$KEEP_DAYS -delete" \
    || die "не удалось удалить устаревшие копии"
}

check_server
create_dump
send_archive
rotate
log "Резервное копирование базы $DB_NAME завершено успешно"
