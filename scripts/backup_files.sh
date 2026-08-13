#!/bin/bash
#
# Резервное копирование файлов MediaWiki на сервер резервных копий.
#
# Использование: backup_files.sh <каталог_приложения> <каталог_копий> [срок_хранения_дней]
# Пример:        backup_files.sh /var/www/mediawiki /backup/files 7

set -uo pipefail

BACKUP_SERVER="ubuntu@10.10.0.33"
LOG_FILE="/var/log/backup_files.log"

SOURCE_DIR="${1:-}"
REMOTE_DIR="${2:-}"
KEEP_DAYS="${3:-7}"
ARCHIVE="/var/tmp/mediawiki-$(date +%F_%H-%M).tar.gz"

log() {
  echo "$(date '+%F %T')  $*" | tee -a "$LOG_FILE"
}

die() {
  log "ОШИБКА: $*"
  exit 1
}

if [ -z "$SOURCE_DIR" ] || [ -z "$REMOTE_DIR" ]; then
  echo "Использование: $0 <каталог_приложения> <каталог_копий> [срок_хранения_дней]"
  echo "Пример:        $0 /var/www/mediawiki /backup/files 7"
  exit 1
fi

check_source() {
  [ -d "$SOURCE_DIR" ] || die "каталог $SOURCE_DIR не существует"
}

check_server() {
  ping -c 1 -W 2 "${BACKUP_SERVER#*@}" >/dev/null 2>&1 \
    || die "сервер резервных копий недоступен"
}

create_archive() {
  log "Архивирую каталог $SOURCE_DIR"
  tar -czf "$ARCHIVE" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")" \
    || die "не удалось создать архив каталога $SOURCE_DIR"
}

send_archive() {
  log "Передаю $(basename "$ARCHIVE") на сервер резервных копий"
  scp -q "$ARCHIVE" "$BACKUP_SERVER:$REMOTE_DIR/" \
    || die "не удалось передать архив на $BACKUP_SERVER"
  rm -f "$ARCHIVE"
}

rotate() {
  log "Удаляю копии старше $KEEP_DAYS дней"
  ssh "$BACKUP_SERVER" "find '$REMOTE_DIR' -name '*.tar.gz' -mtime +$KEEP_DAYS -delete" \
    || die "не удалось удалить устаревшие копии"
}

check_source
check_server
create_archive
send_archive
rotate
log "Резервное копирование каталога $SOURCE_DIR завершено успешно"
