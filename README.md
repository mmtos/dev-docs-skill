# devdocs

Claude Code 프로젝트에 ADR / CIR / 세션 로그 문서 관리 환경을 자동으로 구성하는 스캐폴딩 스킬.

한 번 초기화하면 이후 Claude 응답이 끝날 때마다 Stop 훅이 문서화를 자동으로 처리한다.

---

## 생성되는 산출물

| 경로 | 내용 |
|------|------|
| `docs/adr/` | Architecture Decision Record — 아키텍처 결정 기록 |
| `docs/cir/` | Change Intent Record — 변경 의도·영향 기록 |
| `docs/sessions/` | 개발 세션 로그 |
| `.claude/hooks/auto-document-review.sh` | Stop 훅 (자동 문서화 트리거) |
| `.claude/skills/adr` | ADR 작성 스킬 |
| `.claude/skills/cir` | CIR 작성 스킬 |
| `.claude/skills/session-log` | 세션 로그 스킬 |
| `.claude/skills/session-review` | 세션 리뷰 스킬 |

---

## 설치 방법

### 1. 스킬 파일을 Claude Code 글로벌 경로에 복사

```bash
cp -r devdocs ~/.claude/skills/devdocs
```

### 2. 적용할 프로젝트에서 초기화

Claude Code를 열고 아래 명령 실행:

```
/devdocs init
```

재설치가 필요한 경우 (훅·스킬만 초기화, docs/ 산출물은 유지):

```
/devdocs init --reinstall
```

---

## 자동화 흐름

```
Claude 응답 종료
  → auto-document-review.sh (무한루프 방지 체크)
  → /session-review auto
      → 소스 코드 변경 없음 → 스킵
      → 서브에이전트 스레드 → 스킵
      → 변경 있음 → /adr auto, /cir auto, /session-log auto 조건부 실행
```

---

## 세션 수동 관리

훅이 자동으로 내용을 기록하지만, 세션 생명주기는 직접 관리한다.

```
/session-log new    # 세션 시작
/session-log close  # 세션 종료
```

---

## 문서 파일명 형식

| 타입 | 형식 |
|------|------|
| ADR | `ADR-NNNN-slug.md` |
| CIR | `CIR-NNNN-slug.md` |
| Session | `SES-NNNN-YYYY-MM-DD.md` |
