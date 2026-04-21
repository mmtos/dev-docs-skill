# devdocs 문서 템플릿

---

## ADR 템플릿

파일명: `ADR-{NNNN}-{kebab-case-slug}.md`

```markdown
# ADR-{NNNN}: {제목}

- **상태**: Proposed | Accepted | Deprecated | Superseded by ADR-XXXX
- **날짜**: {YYYY-MM-DD}
- **작성자**: {작성자}

## Context (맥락)

[이 결정이 필요해진 배경과 문제 상황을 서술한다.
현재 상태, 제약 조건, 관련된 기술적/비즈니스적 맥락을 포함.]

## Decision (결정)

[내린 결정을 명확하게 서술한다. 왜 이 결정을 내렸는지 이유 포함.]

## Alternatives Considered (거부된 대안)

| 대안 | 장점 | 단점 | 거부 이유 |
|------|------|------|-----------|
| ... | ... | ... | ... |

## Consequences (결과)

### 긍정적
- ...

### 부정적/리스크
- ...

## References
- ...
```

---

## CIR 템플릿

파일명: `CIR-{NNNN}-{kebab-case-slug}.md`

```markdown
# CIR-{NNNN}: {제목}

- **날짜**: {YYYY-MM-DD}
- **작성자**: {작성자}
- **관련 ADR**: ADR-{NNNN} | 없음

## Intent (목표)

[이 변경으로 달성하려는 목표를 1-3문장으로 서술.]

## Behavior (기대 동작)

[Gherkin 형식으로 주요 동작 시나리오를 기술. 복잡하지 않으면 일반 bullet로 대체 가능.]

```gherkin
Given ...
When ...
Then ...
```

## Constraints (제약 조건)

- [이 변경이 반드시 지켜야 하는 기술적/비즈니스적 제약]

## Decisions (구현 결정)

| 결정 항목 | 선택 | 거부된 대안 | 이유 |
|-----------|------|-------------|------|
| ... | ... | ... | ... |

## References

- 변경 파일:
  - `{파일 경로}` (신규 | 수정 | 삭제)
- 관련 디자인/스펙: ...
```

---

## SES 템플릿

파일명: `SES-{NNNN}-{YYYY-MM-DD}.md`

```markdown
# SES-{NNNN}: {YYYY-MM-DD} 세션

- **상태**: Open | Closed
- **날짜**: {YYYY-MM-DD}
- **이전 세션**: SES-{이전 NNNN} | 없음

## 목표

- [ ] {목표 1}
- [ ] {목표 2}

## 작업 내역

### 1. {작업명}

- **무엇을**: ...
- **왜**: ...
- **결과**: ...

## 결정 사항

- [ ] → ADR-XXXX: {제목}
- [x] → CIR-XXXX: {제목}

## 이슈 / 블로커

- ~~{해결된 이슈}~~ → 해결됨 (방법)
- {미해결 이슈}
```

---

## 상태값 설명

### ADR 상태
- `Proposed` — 제안됨, 아직 결정 안됨
- `Accepted` — 채택됨, 현재 적용 중
- `Deprecated` — 더 이상 유효하지 않음
- `Superseded by ADR-XXXX` — 더 나은 결정으로 대체됨

### SES 상태
- `Open` — 진행 중인 세션
- `Closed` — 완료된 세션
