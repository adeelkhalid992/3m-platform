#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="${ROOT_DIR}/shared/backups"
mkdir -p "$BACKUP_DIR"

: "${MSSQL_SA_PASSWORD:?Set MSSQL_SA_PASSWORD}"

backup_db() {
  local db_name="$1"
  local stamp
  stamp="$(date +%Y%m%d_%H%M%S)"
  local file="${BACKUP_DIR}/${db_name}_${stamp}.bak"
  docker exec erp-sqlserver /opt/mssql-tools18/bin/sqlcmd \
    -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C \
    -Q "BACKUP DATABASE [${db_name}] TO DISK='/backups/$(basename "$file")' WITH INIT, COMPRESSION"
  echo "Backed up ${db_name} -> ${file}"
}

target="${1:-all}"
case "$target" in
  martflow) backup_db "MartFlow_Staging" ;;
  medcounter) backup_db "MedCounter_Staging" ;;
  medtax) backup_db "MedTax_Staging" ;;
  all)
    backup_db "MartFlow_Staging"
    backup_db "MedCounter_Staging"
    backup_db "MedTax_Staging"
    ;;
  *)
    echo "Usage: $0 [martflow|medcounter|medtax|all]"
    exit 1
    ;;
esac