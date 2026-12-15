# 작업 인수인계

마지막 갱신: 2026-12-15

## 목표
Render에 배포하던 백엔드와 외부 PostgreSQL을 병원 안 서버 한 대로 옮긴다.

```
안드로이드 앱 → 병원 와이파이 → http://서버IP:8080
                                [Ubuntu Server 24.04 + Docker Compose]
                                render 백엔드 → PostgreSQL 16
```

## 레포와 브랜치
| 레포 | 작업 브랜치 | 기존 코드 | 로컬 위치 |
|---|---|---|---|
| [render](https://github.com/SonnyJae/render) (Spring Boot, MyBatis) | `feature/onprem-setup` | `master` | `IdeaProjects/render` |
| [MorningCalm](https://github.com/SD-duo/MorningCalm) (Android, Kotlin) | `feature/onprem-app` | `dev` | `IdeaProjects/MorningCalm` |

- 앞으로 두 레포 모두 `main`으로 관리한다. 작업 브랜치에서 `main`으로 PR을 만든다.
- render의 `main`은 기록이 분리돼 있어 작업 브랜치에 한 번 병합해 연결해 두었다.
- 머지는 Squash가 아닌 **merge commit**으로 한다. 그래야 기존 커밋 기록이 남는다.
- render PR #1은 머지하지 않고 닫았다. 필요한 코드는 작업 브랜치에 반영했다.

## 결정 사항
- **병원 와이파이 안에서만 사용한다.** 포트포워딩, 도메인, HTTPS 프록시는 쓰지 않는다.
- DB 접속정보는 환경변수로만 넣는다. 새 서버에는 이전과 다른 비밀번호를 쓴다.
- 재고 사용은 서버가 DB에서 직접 1을 뺀다. 앱이 계산한 수량을 덮어쓰지 않는다.
- 기존 `updateQuantity` API는 예전 앱을 위해 남겨 두었다.

## 완료한 작업
### 백엔드
- `docker-compose.yml`, `Dockerfile`, `.env.example`
- `db/init`: 테이블 생성, 백엔드 전용 계정 `render_app`
- `scripts/import-data.sh`(데이터 복원), `scripts/backup.sh`(백업)
- `PUT /material/useQuantity?id=`: 성공 200, 품목 없음 404, 재고 없음 409
- 음수 수량 400, 없는 품목 404, DB 오류 상세는 서버 로그에만 기록

### 앱
- "사용" 버튼을 `useQuantity`에 연결
- 결과와 실패 이유 표시, 실패 시 입력 유지, 처리 중 중복 클릭 방지
- 서버 주소를 `gradle.properties`의 `morningcalm.serverUrl`로 분리

## 검증 상태
확인함:
- 임시 PostgreSQL 16에서 백업 106건 복원, API 동작, 재고 12개에 동시 20회 요청 시 12회만 성공
- 앱 Kotlin 코드 컴파일, 앱 통신 코드와 실제 백엔드 연동

**아직 확인하지 못함:**
- Docker 이미지 빌드, Compose 실행, `scripts/*.sh` 실행
- APK 빌드와 실제 기기 화면 (작업 PC에 Android SDK와 Docker가 없었음)

## 현재 상태
- 두 작업 브랜치를 push했고, `main`으로 가는 PR은 아직 없다.
- 서버 PC에 Ubuntu와 Docker를 설치하는 단계다. 서버 IP는 정해지지 않았다.
- 앱의 서버 주소는 아직 기존 Render 쪽 주소다.

## 남은 작업
1. [ ] 서버 PC에 Ubuntu Server 24.04 LTS와 Docker 설치, 공유기에서 IP 고정
2. [ ] `docs/DEPLOY.md`대로 실행하고 데이터 복원
   - 백업 파일은 git에 없다. 사용자에게 받아 서버로 직접 복사한다.
   - 복원 후 106건인지 확인한다. 최신 백업으로 바꾸면 건수가 다를 수 있다.
3. [ ] `scripts/backup.sh`를 cron에 등록하고 **복구까지 시험**, 다른 장비에도 사본 보관
4. [ ] 앱에 서버 주소 적용. 두 곳을 같은 IP로 바꾼다.
   - `gradle.properties`: `morningcalm.serverUrl=http://서버IP:8080/`
   - `app/src/main/res/xml/network_security_config.xml`: 주석을 풀고 IP 입력
5. [ ] APK를 빌드해 병원 와이파이에서 조회, 등록, 수정, 사용, 삭제 시험
6. [ ] PR 생성과 `main` 머지. 머지 전에 Render의 배포 브랜치를 확인한다.
7. [ ] 앱 설치 전환 후 1~2주 지켜보고 Render와 기존 DB 정리

## 사용자에게 확인할 것
- [ ] 환자용 와이파이가 직원용과 분리돼 있는가? 같은 망이면 **운영 전에 API 인증을 추가**한다.
- [ ] 백업의 마지막 수정일(2026-06-16) 이후에도 재고가 바뀌었는가? 그렇다면 최신 백업이 필요하다.
- [ ] 앱의 "IBS [Abt]"와 "오스템TS [Abt]" 탭이 둘 다 분류 `5`를 보여준다. 의도한 것인가?
- [ ] 분류 `0`인 품목 1건은 앱의 어느 탭에도 나오지 않는다. 어떤 분류가 맞는가?

## 주의할 점
- **새 앱은 새 서버와 함께 배포한다.** 기존 Render 서버에는 `useQuantity`가 없어 "사용" 버튼이 동작하지 않는다.
- Render가 머지 대상 브랜치를 자동 배포한다면, `SPRING_DATASOURCE_*` 환경변수가 없을 때 기존 서비스가 멈춘다.
- 전환이 끝날 때까지 `master`와 `dev`를 삭제하지 않는다.
- `docker compose down -v`는 DB 데이터까지 삭제한다.
- `db/init`은 DB 볼륨이 비어 있는 첫 실행 때만 적용된다.
- 로컬 실행에는 `SPRING_DATASOURCE_URL`, `SPRING_DATASOURCE_USERNAME`, `SPRING_DATASOURCE_PASSWORD`가 필요하다.
