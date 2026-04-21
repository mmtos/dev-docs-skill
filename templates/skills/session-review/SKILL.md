---
name: session-review
description: ""
user-invocable: true
argument-hint: "[auto]"
---

# 세션 리뷰 오케스트레이터

Stop hook이 강제 실행하는 오케스트레이터. 대화를 분석하고 `/adr auto`, `/cir auto`, `/session-log auto`를 조건부 실행한다.

## `/session-review auto`

### 0단계: 메인 스레드 가드 (최우선)

Agent 도구로 생성된 서브에이전트이거나 백그라운드 에이전트인 경우:
1. 로그 기록: `echo "[$(date '+%Y-%m-%d %H:%M:%S')] [session-review] SKIP: 메인 스레드 아님" >> logs/hooks.log`
2. 즉시 종료. 이하 단계 일절 실행하지 않는다.

메인 대화 스레드에서만 1단계로 진행.

### 0.5단계: 소스 코드 변경 관련성 가드

이번 대화가 **소스 코드 변경**을 포함하는지 판단한다.

**기록 대상** (→ 1단계로 진행):
- 소스 코드 작성/수정/리팩토링
- 기능 추가/버그 수정/테스트 작성
- API, 스키마, 설정 파일 변경
- 아키텍처/설계 결정

**기록 제외** (→ early return):
- hook/스킬/devdocs 도구 자체 수정
- 단순 질문/답변/탐색
- 문서 도구 템플릿 수정
- 기타 인프라 설정 작업

기록 제외인 경우:
1. 로그: `echo "[$(date '+%Y-%m-%d %H:%M:%S')] [session-review] SKIP: 소스 코드 변경 아님 | 요약: <1줄>" >> logs/hooks.log`
2. 즉시 종료.

### 1단계: 완료 상태 판단

대화 전체를 분석해 3가지 중 하나를 결정:

- **completed**: 요청 작업이 완전히 끝남 (코드 구현/버그 수정 완료 등)
- **in-progress**: 작업 시작했으나 미완료, 에러로 중단, 일부만 완료
- **no-task**: 실질적 코드 변경 없음 (탐색/조사만)

### 2단계: 판단 로깅 (반드시 실행)

```bash
echo "[$(date '+%Y-%m-%d %H:%M:%S')] [session-review] STATUS: <completed|in-progress|no-task> | 요약: <1줄>" >> logs/hooks.log
```

### 3단계: 상태별 후속 스킬 실행

**completed**:
1. `/adr auto`
2. `/cir auto`
3. `/session-log auto`

**in-progress**:
1. `/adr auto`
2. `/cir auto`
3. `/session-log auto`

**no-task**:
```bash
echo "[$(date '+%Y-%m-%d %H:%M:%S')] [session-review] SKIP: 후속 스킬 전체 생략 | 이유: 실질적 작업 없음" >> logs/hooks.log
```
모든 후속 스킬 건너뜀.

## 작업 원칙
- 절대 사용자에게 질문하지 않는다
- 2단계 로깅은 어떤 경우든 반드시 수행
- 각 후속 스킬의 내부 판단(문서 작성 필요 여부)은 해당 스킬에 위임
