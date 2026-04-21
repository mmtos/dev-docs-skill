---
name: adr
description: ""
user-invocable: true
argument-hint: "[new <제목>|auto|list|show <번호>|update <번호>]"
---

# ADR (Architecture Decision Record) 관리

ADR 저장 경로: `$CLAUDE_PROJECT_DIR/docs/adr/`

## 명령어

### `/adr new <제목>`
새 ADR을 생성한다.
1. `docs/adr/ADR-*.md` 스캔해 다음 번호(`ADR-NNNN`) 결정
2. 파일 생성: `docs/adr/ADR-NNNN-<slug>.md`
3. 사용자와 대화하며 각 섹션을 채운다

### `/adr auto`
Stop hook 체인에서 호출되는 자동 모드. 사용자에게 묻지 않는다.

1. 이번 대화에서 **아키텍처 수준** 결정이 있었는지 판단
   - 해당: 기술 스택 선택, 패턴 채택, 라이브러리 교체, 시스템 구조 결정, API 설계
   - 비해당: 단순 구현 세부사항, 버그 수정, 코드 스타일
2. 판단 결과 로깅 (반드시):
   ```bash
   echo "[$(date '+%Y-%m-%d %H:%M:%S')] [adr] DECISION: 작성|불필요 | 이유: <1줄>" >> logs/hooks.log
   ```
3. 불필요하면 종료. 필요하면:
4. 다음 번호 계산, 대화에서 제목/맥락/결정/대안/결과 추론해 파일 생성
5. 정보 부족 시 `[TODO]`로 표시, 사용자에게 질문 금지
6. 생성한 ADR 번호와 제목을 한 줄로 보고

### `/adr list`
전체 ADR을 번호/제목/상태 테이블로 출력.

### `/adr show <번호>`
해당 ADR 전체 내용 출력.

### `/adr update <번호>`
상태 변경 또는 내용 수정.

## 템플릿

```markdown
# ADR-NNNN: <제목>

- **상태**: Proposed | Accepted | Deprecated | Superseded by ADR-XXXX
- **날짜**: YYYY-MM-DD
- **작성자**: <이름>

## Context (맥락)
이 결정이 필요한 배경. 현재 상황, 제약 조건, 영향 요인.

## Decision (결정)
무엇을 결정했는지 명확하게.

## Alternatives Considered (거부된 대안)
| 대안 | 장점 | 단점 | 거부 이유 |
|------|------|------|-----------|

## Consequences (결과)
### 긍정적
### 부정적/리스크

## References
```

## 원칙
- ADR은 아키텍처 수준 결정에만. 기능 수준은 CIR
- 거부된 대안과 이유가 선택만큼 중요 — 반드시 기록
- 번호 재사용 금지
