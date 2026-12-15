#!/bin/bash
# 백엔드 전용 계정. 데이터 조회/수정만 가능하고 테이블 구조는 바꿀 수 없다.
set -e
psql -v ON_ERROR_STOP=1 -v app_password="$APP_DB_PASSWORD" \
     --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<'SQL'
CREATE ROLE render_app LOGIN PASSWORD :'app_password';
GRANT USAGE ON SCHEMA mc TO render_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON mc.dental_materials TO render_app;
SQL
