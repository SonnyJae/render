# 온프레미스 서버 설치

병원 와이파이 안에서만 쓰는 구성이다. 공유기에서 포트를 외부로 열지 않는다.
필요한 것: Ubuntu Server 24.04 LTS, Docker Engine과 Compose 플러그인, 서버 고정 IP.

## 1. 실행
```bash
cp .env.example .env
chmod 600 .env
nano .env                 # 비밀번호 2개 입력
docker compose up -d --build
docker compose ps         # db가 healthy, api가 running
```

## 2. 기존 데이터 넣기 (최초 1회)
백업 파일은 git에 없으므로 서버로 직접 복사한다.
```bash
bash scripts/import-data.sh "백업파일.txt"
curl http://localhost:8080/material/selectAll
```

## 3. 매일 백업
`crontab -e`에 추가한다. 경로는 실제 설치 위치로 바꾼다.
```
0 3 * * * bash /home/사용자/render/scripts/backup.sh >> /home/사용자/render-backup.log 2>&1
```
같은 디스크의 백업은 디스크가 고장 나면 함께 사라진다. `backups/`를 다른 장비에도 복사한다.

복구 (현재 데이터를 백업 시점으로 덮어쓴다):
```bash
docker compose stop api
docker compose exec -T db pg_restore -U postgres -d morningcalm --clean --if-exists -1 < backups/파일명.dump
docker compose start api
```

## 참고
- `db/init`은 DB 볼륨이 비어 있을 때만 실행된다. 이후 구조 변경은 직접 적용해야 한다.
- `docker compose down -v`는 **DB 데이터까지 삭제**한다.
- 아직 API 인증이 없다. 환자용 와이파이와 같은 망이면 인증을 넣기 전에는 운영하지 않는다.
- 로컬 실행 시 `SPRING_DATASOURCE_URL`, `SPRING_DATASOURCE_USERNAME`, `SPRING_DATASOURCE_PASSWORD`를 IntelliJ 실행 구성에 넣는다.
