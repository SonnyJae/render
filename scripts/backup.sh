#!/bin/bash
# DB 전체를 backups/에 저장하고 30일 지난 백업을 지운다.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
mkdir -p backups
out="backups/morningcalm-$(date +%Y%m%d-%H%M%S).dump"
trap 'rm -f "$out.tmp"' EXIT
docker compose exec -T db pg_dump -U postgres -Fc morningcalm > "$out.tmp"
mv "$out.tmp" "$out"
find backups -name 'morningcalm-*.dump' -mtime +30 -delete
echo "백업 완료: $out"
