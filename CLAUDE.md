# render (모닝캄치과 재고관리 백엔드)

작업을 시작하기 전에 `docs/HANDOFF.md`를 읽는다. 현재 상태, 결정 사항, 남은 작업이 있다.
작업 단계가 끝나면 `docs/HANDOFF.md`의 "현재 상태"와 "남은 작업"을 갱신한다.

- 답변, 커밋 메시지, 문서는 한글로 쓴다.
- 앱 레포(https://github.com/SD-duo/MorningCalm)와 함께 개발한다. API를 바꾸면 앱도 확인한다.
- 공개 레포다. `.env`, 비밀번호, 재고 백업 파일을 커밋하지 않는다.
- 빌드와 테스트: `./gradlew build` (JDK 17, 실제 DB 불필요)
