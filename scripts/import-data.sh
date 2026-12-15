#!/bin/bash
# INSERT 형식 백업 파일을 새 DB에 넣는다. 하나라도 실패하면 전부 취소된다.
# 사용법: scripts/import-data.sh "백업파일.txt"
set -euo pipefail
[ $# -eq 1 ] || { echo "사용법: $0 백업파일" >&2; exit 1; }
file=$(realpath "$1")
[ -r "$file" ] || { echo "파일을 읽을 수 없습니다: $file" >&2; exit 1; }
cd "$(dirname "$0")/.."
cat "$file" db/after-restore.sql |
    docker compose exec -T db psql -v ON_ERROR_STOP=1 -q -1 -U postgres -d morningcalm
