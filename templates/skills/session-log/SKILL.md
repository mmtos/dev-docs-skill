---
name: session-log
description: ""
user-invocable: true
argument-hint: "[new|auto|current|list|show <번호>|close|summary]"
---

# 세션 로그 관리

개발 작업의 히스토리를 세션 단위로 관리한다.
다음 대화에서 이전 맥락을 빠르게 복원하기 위함.

**기록 대상**: 소스 코드 변경, 기능 구현, 버그 수정, 리팩토링, 설계 결정
**기록 제외**: hook/스킬/devdocs 도구 수정, 단순 질문/답변, 환경 설정 작업

저장 경로: `$CLAUDE_PROJECT_DIR/docs/sessions/`

## 명령어

### `/session-log new`
새 세션 로그 생성.
1. `docs/sessions/SES-*.md` 스캔해 다음 번호 결정
2. 파일 생성: `docs/sessions/SES-NNNN-YYYY-MM-DD.md`
3. 이전 세션의 "다음에 할 일"이 있으면 이번 세션 목표에 자동 포함

### `/session-log auto`
Stop hook 체인에서 호출되는 자동 모드. 사용자에게 묻지 않는다.

**선행 판단**: 이번 대화에 소스 코드 변경 관련 작업이 있었는가?

판단 결과 로깅 (반드시):
```bash
echo "[$(date '+%Y-%m-%d %H:%M:%S')] [session-log] DECISION: 작성|불필요 | 이유: <1줄>" >> logs/hooks.log
```

기록 대상인 경우:
1. 열린 세션(상태: Open)이 있으면 → "작업 내역" 섹션에 항목 추가
2. 열린 세션이 없으면 → 새 세션 생성, 작업 내역 자동 채움
3. 생성/업데이트한 세션 번호를 한 줄로 보고
4. 절대 사용자에게 질문하지 않는다 — 정보 부족 시 추론 범위까지만 채움

### `/session-log current`
현재 열린 세션 출력.

### `/session-log list`
전체 세션을 번호/날짜/상태로 테이블 출력.

### `/session-log show <번호>`
해당 세션 전체 내용 출력.

### `/session-log close`
현재 세션 마감. 상태를 Closed로 변경, "다음에 할 일" 정리.

### `/session-log summary`
전체 세션 히스토리를 시간순으로 요약.

## 템플릿

```markdown
# SES-NNNN: YYYY-MM-DD 세션

- **상태**: Open | Closed
- **날짜**: YYYY-MM-DD
- **이전 세션**: SES-XXXX | 없음

## 목표
- [ ] ...

## 작업 내역

### 1. <작업 제목>
- **무엇을**: 구체적으로 어떤 코드/기능을 변경했는지
- **왜**: 어떤 요구사항 또는 버그 때문인지
- **결과**: 변경 후 동작 상태

## 결정 사항
- [ ] → ADR-XXXX: <제목>
- [x] → CIR-XXXX: <제목>

## 이슈 / 블로커
- ~~해결된 이슈~~ → 해결됨 (방법)
- 미해결 이슈

## 다음에 할 일
- [ ] ...
```

## 원칙
- 세션은 하루에 여러 개 열 수 있다
- 이전 세션의 "다음에 할 일"은 새 세션의 "목표"로 자동 이관
- 세션 마감 시 반드시 "다음에 할 일" 기록 — 컨텍스트 단절 방지
- 소스 코드 변경과 무관한 작업은 기록하지 않는다
