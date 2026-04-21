---
name: devdocs
description: >
  개발 프로젝트에 ADR/CIR/SES 문서 관리 환경을 초기화하는 스캐폴딩 스킬.
  "/devdocs init" 또는 "devdocs 초기화", "ADR/CIR/세션 문서 환경 만들어줘" 같이
  명시적으로 초기화를 요청할 때만 호출.
  초기화 후에는 Stop 훅이 모든 문서화를 자동으로 처리한다. 별도 호출 불필요.
---

# devdocs

## 명령어

| 명령 | 동작 |
|------|------|
| `/devdocs init` | 최초 설치. 이미 존재하는 항목은 건너뜀 |
| `/devdocs init --reinstall` | 훅/스킬을 삭제 후 재설치. **docs/ 산출물은 절대 건드리지 않음** |

---

`/devdocs init` 설치 대상:
- `docs/adr/`, `docs/cir/`, `docs/sessions/` 디렉토리
- `.claude/hooks/auto-document-review.sh` — Stop 훅 (무한루프 방지 내장)
- `.claude/skills/` — adr, cir, session-log, session-review 스킬 4종
- `.claude/settings.json` — Stop 훅 등록

이후 자동 흐름:
```
Claude 응답 종료
  → auto-document-review.sh (stop_hook_active 체크 → 무한루프 방지)
  → /session-review auto 강제 실행
      → 메인 스레드 가드 (서브에이전트 방지)
      → 소스 코드 변경 관련성 가드
      → completed / in-progress / no-task 판단
      → /adr auto, /cir auto, /session-log auto 조건부 실행
```

---

## init 절차

### 1. 디렉토리 생성

```bash
mkdir -p docs/adr docs/cir docs/sessions logs
```

### 1.5. .gitignore 처리

`.gitignore`에 `logs/hooks.log`가 없으면 추가:

```bash
grep -qxF 'logs/hooks.log' .gitignore 2>/dev/null || echo 'logs/hooks.log' >> .gitignore
```

`.gitignore`가 없으면 새로 생성.

### 2. 훅 설치

`~/.claude/skills/devdocs/templates/hooks/auto-document-review.sh` 를
`.claude/hooks/auto-document-review.sh` 로 복사하고 실행 권한 부여:

```bash
mkdir -p .claude/hooks
cp ~/.claude/skills/devdocs/templates/hooks/auto-document-review.sh .claude/hooks/
chmod +x .claude/hooks/auto-document-review.sh
```

### 3. 스킬 설치

각 스킬 디렉토리가 이미 존재하면 건너뛴다 (사용자 커스터마이징 보존).
존재하지 않는 것만 복사:

```bash
mkdir -p .claude/skills
for skill in adr cir session-log session-review; do
  if [ ! -d ".claude/skills/$skill" ]; then
    cp -r ~/.claude/skills/devdocs/templates/skills/$skill .claude/skills/
    echo "설치: .claude/skills/$skill"
  else
    echo "건너뜀 (이미 존재): .claude/skills/$skill"
  fi
done
```

### 4. settings.json 업데이트

`.claude/settings.json`을 읽어 `auto-document-review.sh`가 이미 Stop 훅에 등록되어 있는지 확인한다.
이미 있으면 이 단계를 건너뛴다 (중복 등록 방지).
없으면 `hooks.Stop` 배열에 추가. 기존 Stop 항목이 있으면 병합, 없으면 새로 추가.

확인 방법: `.claude/settings.json` 파일에서 `auto-document-review.sh` 문자열을 grep.

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "$CLAUDE_PROJECT_DIR/.claude/hooks/auto-document-review.sh",
            "timeout": 30
          }
        ]
      }
    ]
  }
}
```

파일이 없으면 위 내용으로 새로 생성.

### 5. docs/README.md 생성

```markdown
# docs

| 디렉토리 | 용도 | 파일명 형식 |
|----------|------|-------------|
| adr/ | Architecture Decision Record — 아키텍처 결정 기록 | ADR-NNNN-slug.md |
| cir/ | Change Intent Record — 변경 의도/영향 기록 | CIR-NNNN-slug.md |
| sessions/ | 개발 세션 로그 | SES-NNNN-YYYY-MM-DD.md |

## 자동화
Stop 훅이 매 응답 종료 시 session-review → adr/cir/session-log auto 를 실행한다.
소스 코드 변경이 없거나 서브에이전트 스레드인 경우 자동 스킵.
```

### 6. 완료 메시지

```
devdocs 초기화 완료.

[신규 설치 / 건너뜀] 형식으로 각 항목 보고:
  ✓ docs/adr/, docs/cir/, docs/sessions/, logs/
  ✓ logs/hooks.log → .gitignore
  ✓ .claude/hooks/auto-document-review.sh
  ✓|건너뜀 .claude/skills/adr (이미 존재 시 건너뜀)
  ✓|건너뜀 .claude/skills/cir
  ✓|건너뜀 .claude/skills/session-log
  ✓|건너뜀 .claude/skills/session-review
  ✓|건너뜀 .claude/settings.json Stop 훅 (이미 등록 시 건너뜀)

이제부터 소스 코드 변경이 있는 대화가 끝나면 자동으로 문서화됩니다.
첫 세션을 시작하려면: /session-log new
```

---

## --reinstall 절차

`docs/adr/`, `docs/cir/`, `docs/sessions/` 는 절대 삭제하지 않는다.
훅과 스킬만 초기화한다.

### 1. 훅/스킬 삭제

```bash
rm -f .claude/hooks/auto-document-review.sh
rm -rf .claude/skills/adr .claude/skills/cir .claude/skills/session-log .claude/skills/session-review
```

### 2. settings.json에서 훅 항목 제거

`.claude/settings.json`을 읽어 `hooks.Stop` 배열에서 `auto-document-review.sh`를 포함한 항목을 제거한다.
Stop 배열이 비게 되면 `hooks.Stop` 키 자체를 제거한다.
다른 설정값은 건드리지 않는다.

### 3. 일반 init 절차 실행

위 "init 절차" 1~6단계를 그대로 실행한다.
(스킬 단계에서 이제 디렉토리가 없으므로 전부 새로 설치됨)

---

## 세션 수동 열기/닫기

세션 파일 자체는 사용자가 명시적으로 열고 닫는다.
훅은 작업 내역을 자동으로 기록하지만 세션 생명주기는 수동 관리.

- 열기: `/session-log new`
- 닫기: `/session-log close`

---

## 참고

- 문서 타입별 템플릿: `references/templates.md`
- 훅 무한루프 방지 원리: `stop_hook_active=true` 이면 pass-through
