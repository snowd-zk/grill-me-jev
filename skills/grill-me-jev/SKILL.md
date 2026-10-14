---
name: grill-me-jev
description: >-
  TypeSafe AI (Jev System One: jev-1.13.0) 결합형 인터랙티브 기획/설계 인터뷰 스킬.
  시스템 내장 /grill-me의 한계(미선택 옵션 소멸, 추천 근거 부족, 대안 탐색 불가)를 극복하여
  1) 모든 선택지 채팅창 및 decision_records.md 아티팩트 영구 기록(Double Archiving),
  2) Jev 1.13 최신 규격을 통한 각 옵션별 보정 확률/신뢰도/트레이드오프 사전 평가 (Context Rot 방지 및 Fan-out 최적화),
  3) 인터뷰 완료 후 What-If 대안 시뮬레이션 및 분기 롤백(Fork & Re-generate)을 제공합니다.
  /grill-me-jev, /grill-me:jev, 또는 아키텍처/기획 인터뷰 요청 시 활성화됩니다.
---

# Grill-Me Jev (v2) — TypeSafe AI 결합형 의사결정 수렴 스킬

`grill-me-jev`는 Antigravity의 기존 인터랙티브 인터뷰(`ask_question`)에 **TypeSafe AI의 Jev (`jev-1.13.0` / `jev-latest`)** 초고속 정형 판단 모델과 **What-If 의사결정 트리 브랜칭**을 결합한 차세대 설계 인터뷰 시스템입니다.

---

## 1. 기존 grill-me 대비 4대 핵심 개선점

| 비교 항목 | 기존 grill-me (V1) | 🔥 grill-me-jev (V2) |
|---|---|---|
| **선택지 보존** | 답변 제출 즉시 미선택 옵션 접힘/소멸 | **채팅 본문 + `decision_records.md` 아티팩트 영구 기록 (Double Archiving)** |
| **추천 신뢰도** | 단순 텍스트 `(Recommended)` 표기 | **Jev 1.13 초고속 평가(보정 확률 % 및 신뢰도 점수)** |
| **사용자 고민 경감** | 옵션별 리스크/트레이드오프 파악 어려움 | **Jev 의사결정 가이드 카드(추천 사유·리스크 브리핑)** |
| **사후 대안 탐색** | 결과물 불만족 시 이전 분기 추적 불가 | **What-If 가상 시뮬레이션 & 특정 분기 즉시 롤백(Fork & Re-generate)** |

---

## 2. 인터뷰 진행 표준 파이프라인 (Execution Pipeline)

```mermaid
flowchart TD
    Q_GEN["1. 설계/기획 질문 & 선택지 도출"] --> JEV_EVAL["2. typesafe_evaluate 백그라운드 호출 (0.3s)<br/>(Jev 1.13: 보정 확률, 신뢰도, 트레이드오프 산출)"]
    JEV_EVAL --> CHAT_LOG["3. 채팅 본문에 [Jev Decision Guide] 카드 선제 출력<br/>(모든 옵션 A, B, C, D 상세 및 추천 확률 명시)"]
    CHAT_LOG --> ARTIFACT_SYNC["4. decision_records.md 아티팩트에 질문 및 후보군 기록"]
    ARTIFACT_SYNC --> ASK_USER["5. ask_question 모달 호출 (Jev 확률 반영 옵션)"]
    ASK_USER --> CHOICE_MADE["6. 사용자 선택 접수"]
    CHOICE_MADE --> UPDATE_RECORD["7. decision_records.md 업데이트 (선택안 vs 탈락 대안)"]
    UPDATE_RECORD --> HAS_MORE{"다음 질문 존재?"}
    HAS_MORE -- Yes --> Q_GEN
    HAS_MORE -- No --> BUILD_PROD["8. 최종 결과물(코드/설계서) 생성"]
    BUILD_PROD --> WHAT_IF["9. What-If 대안 시뮬레이션 & 롤백 가이드 제공"]

    style JEV_EVAL fill:#E7F3FF,stroke:#0866F5,stroke-width:2px,color:#101B2F
    style CHAT_LOG fill:#FFFFFF,stroke:#0866F5,color:#101B2F
    style WHAT_IF fill:#E7F3FF,stroke:#0649C8,stroke-width:2px,color:#101B2F
```

---

## 3. 세부 단계별 실행 지침 (Jev 1.13 최적화 규격)

### [1단계] Jev System One 사전 평가 (`typesafe_evaluate`)
질문과 2개 이상의 선택지 후보를 구성한 후, `ask_question`을 띄우기 직전에 `typesafe_evaluate` MCP 도구를 호출합니다.

> ⚠️ **Context Rot 방지 지침**:
> `state`에 전체 대화나 무관한 코드를 그대로 주입하지 마십시오. 현재 판단에 필요한 `target_goal`, `constraints`, `tech_stack` 중심의 정제된 JSON 객체로 전달합니다.

```json
{
  "model": "jev-latest",
  "state": {
    "project": "ST Trading Platform",
    "goal": "투자자와 운영사 간의 실시간 정산 시연",
    "constraints": "데모 발표 시간 3분, 가독성 최우선"
  },
  "questions": {
    "ui_persona": {
      "type": "choice",
      "instructions": "주어진 데모 목표와 제약 조건에 가장 적합한 UI 구성 방식을 선택하시오.",
      "criteria": {
        "dual_view": "2단 듀얼 뷰: 모바일 MTS와 사내 포털을 한 화면에 나란히 배치하여 실시간 동기화 시연",
        "single_mobile": "모바일 단독 뷰: 투자자 화면에만 집중하여 직관성 극대화",
        "single_portal": "사내 포털 단독 뷰: 증권사 정산 워크플로에만 집중"
      }
    }
  }
}
```

> 💡 **Tip (Speculative Fan-out)**:  
> 연속되는 질문(예: 화면 뷰 + 비즈니스 시나리오)이 미리 정의 가능한 경우, 단일 `typesafe_evaluate` 호출에 여러 질문을 한 번에 묶어 요청하면 State 수신이 1회로 통합되어 레이턴시가 크게 단축됩니다.

### [2단계] 채팅창 전체 옵션 선제 브리핑 (Options Pre-print)
Antigravity 모달(`ask_question`)이 닫힌 뒤에도 모든 대안이 영구 보존되도록, **모달 호출 직전 채팅 마크다운으로 모든 선택지를 브리핑**합니다:

> **📋 [Q1. 화면 중심 페르소나 설정]**  
> ⚡ **Jev System 1 사전 평가 결과 (jev-1.13.0)**:
> - **옵션 A (Jev 78% 추천)**: 2단 듀얼 뷰 (투자자 MTS + 증권사 포털)  
>   - *장점*: 실시간 청약-정산 연동 시연 효과 극대화  
>   - *고려사항*: 반응형 레이아웃 및 상태 동기화 구현 복잡도 증가  
> - **옵션 B (22%)**: 투자자 MTS 단독 뷰  
>   - *장점*: 집중도 높은 모바일 UX, 신속한 1차 프로토타이핑  
>   - *고려사항*: 증권사 백오피스 정산 흐름 시연 불가  

### [3단계] `ask_question` 대화형 위젯 호출
Jev의 확률 정보를 접목하여 옵션을 구성하고 질문을 던집니다:
```json
{
  "questions": [
    {
      "question": "v2 시나리오 데모에서 '고객이 실제로 사용하는 모습'을 가장 생생하게 전달하기 위해 어떤 시점의 화면을 중심으로 재현할까요?",
      "options": [
        "(Recommended - Jev 78%) 2단 듀얼 뷰: [투자자 MTS] + [증권사 포털] 실시간 연동 시나리오",
        "투자자 모바일 MTS 단독 뷰: 엔드유저 공모 및 배당금 수령 여정에 집중"
      ],
      "is_multi_select": false
    }
  ]
}
```

### [4단계] 의사결정 레코드(`decision_records.md`) 아티팩트 실시간 갱신
모든 인터뷰 턴마다 Artifact 디렉토리에 `decision_records.md`를 생성/갱신합니다:

```markdown
# 🏛️ Architecture Decision Records (Grill-Me Jev)

| 번호 | 질문 | 최종 채택 (Selected) | 검토된 대안 (Unselected Alternatives) | Jev 평가 & 채택 사유 |
|:---:|:---|:---|:---|:---|
| **Q1** | 화면 페르소나 설정 | **2단 듀얼 뷰** (78%) | • 투자자 단독 뷰 (22%)<br/>• 사내 포털 단독 뷰 (0%) | 증권사 승인 프로세스를 실시간 체감하기 위해 듀얼 뷰 채택 |
| **Q2** | 비즈니스 스토리라인 | **전주기 라이프사이클** (85%) | • 단기 공모 청약 집중형 (15%) | 토큰증권 특유의 분기 배당 정산 매력을 강조 |
```

---

## 4. What-If 대안 탐색 & 분기 롤백 가이드라인

결과물(코드, 컴포넌트, 문서 등) 생성이 완료된 직후, 에이전트는 반드시 하단에 **What-If 대안 시뮬레이션 카드**를 제시합니다.

### 출력 포맷 예시:
```markdown
---
### 🔮 What-If 대안 시뮬레이션 (Alternative Exploration)
만약 앞선 인터뷰에서 다른 선택지를 골랐다면 어떻게 달라졌을까요?

1. **[Q1에서 '투자자 단독 뷰'를 골랐다면?]**
   - 렌더링 오버헤드가 40% 감소하고 모바일 뷰 완성도가 높아집니다.
   - 단, 운영자 정산 화면이 제외되어 B2B 기관 데모 설득력은 약화됩니다.
2. **[Q2에서 '단기 청약 집중형'을 골랐다면?]**
   - 배당금 계산 로직이 생략되어 코드가 간결해집니다.

> 💡 **분기 재설정(Rollback & Fork) 안내**:  
> 결과물을 변경하고 싶으시다면 언제든 **"Q1을 투자자 단독 뷰로 바꿔서 다시 만들어줘"**라고 말씀해 주세요. 해당 분기점으로 즉시 롤백하여 재구현합니다.
```

---

## 5. 트리거 및 활성화 조건

- 사용자가 `/grill-me-jev`, `/grill-me:jev`, `/grill-me:v2` 입력 시
- "설계 인터뷰 진행해줘", "grill-me-jev로 기획 검토해줘" 등 질문 기반 요구사항 수렴 요청 시
- 기존 `/grill-me`와 상충되지 않고 독립적으로 실행 가능
