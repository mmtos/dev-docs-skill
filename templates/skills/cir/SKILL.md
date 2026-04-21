---
name: cir
description: ""
user-invocable: true
argument-hint: "[new <제목>|auto|list|show <번호>|update <번호>]"
---

# CIR (Change Intent Record) 관리

CIR 저장 경로: `$CLAUDE_PROJECT_DIR/docs/cir/`

## 명령어

### `/cir new <제목>`
새 CIR을 생성한다.
1. `docs/cir/CIR-*.md` 스캔해 다음 번호(`CIR-NNNN`) 결정
2. 파일 생성: `docs/cir/CIR-NNNN-<slug>.md`
3. 사용자와 대화하며 각 섹션을 채운다

### `/cir auto`
Stop hook 체인에서 호출되는 자동 모드. 사용자에게 묻지 않는다.

1. 이번 대화에서 **기능 수준** 코드 변경이 있었는지 판단
   - 해당: 기능 구현, 버그 수정, 리팩토링, API 라우트 변경
   - 비해당: 탐색/조회만, 아키텍처 결정만(→ ADR), 문서/설정만
2. 판단 결과 로깅 (반드시):
   ```bash
   echo "[$(date '+%Y-%m-%d %H:%M:%S')] [cir] DECISION: 작성|불필요 | 이유: <1줄>" >> logs/hooks.log
   ```
3. 불필요하면 종료. 필요하면:
4. 다음 번호 계산, 대화에서 Intent/Behavior/Constraints/Decisions 추론해 파일 생성
5. 정보 부족 시 `[TODO]`, 사용자에게 질문 금지
6. 생성한 CIR 번호와 제목을 한 줄로 보고

### `/cir list`
전체 CIR을 번호/제목 테이블로 출력.

### `/cir show <번호>`
해당 CIR 전체 내용 출력.

### `/cir update <번호>`
내용 수정.

## 템플릿

```markdown
# CIR-NNNN: <제목>

- **날짜**: YYYY-MM-DD
- **작성자**: <이름>
- **관련 ADR**: ADR-XXXX (있는 경우)

## Intent (목표)
이 변경으로 달성하려는 것.

## Behavior (기대 동작)
```gherkin
Given <전제 조건>
When <동작>
Then <기대 결과>
```

## Constraints (제약 조건)
반드시 지켜야 할 제약 (성능, 호환성, 의존성 등).

## Decisions (구현 결정)
| 결정 항목 | 선택 | 거부된 대안 | 이유 |
|-----------|------|-------------|------|

### AI 지시 맥락 (해당 시)
AI에게 어떤 지시를 했고, 왜 그렇게 지시했는지.

## References
변경 파일 목록, 관련 이슈/PR.
```

## 원칙
- CIR은 기능 수준 구현 결정에만. 아키텍처 수준은 ADR
- AI 기반 개발의 "왜 그렇게 지시했는가"를 기록하는 것이 핵심
- 번호 재사용 금지
