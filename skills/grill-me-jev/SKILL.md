---
name: grill-me-jev
description: >-
  TypeSafe AI (Jev System One: jev-1.16.0 LTSafe) 결합형 인터랙티브 기획 및 설계 인터뷰 스킬.
  원자적 단일 턴 ask_question 호출로 선택지 위젯 누락을 원천 차단하고,
  바쁠 때 원클릭 '전체 옵션 A(Jev 1위 추천) 일괄 진행' 패스트트랙,
  채팅창 및 decision_records.md 이중 영구 보존(Double Archiving),
  What-If 대안 시뮬레이션 및 분기 롤백(Fork & Re-generate)을 제공한다.
  /grill-me-jev, /grill-me:jev, /grill-me-jev --fast 또는 설계 인터뷰 요청 시 활성화한다.
---

# Grill-Me Jev (v1.2) — TypeSafe AI 결합형 의사결정 수렴 스킬

`grill-me-jev`는 Antigravity의 인터랙티브 인터뷰(`ask_question`)에 **TypeSafe AI의 최신 LTSafe 모델 Jev (`jev-1.16.0`)**와 **원클릭 전체 옵션 A 패스트트랙**, **원자적 위젯 호출 보장**, **What-If 의사결정 트리 브랜칭**을 결합한 설계 수렴 시스템이다.

---

## 1. 핵심 개선 사항 및 기능 비교

| 비교 항목 | 기존 내장 `/grill-me` (V1) | `grill-me-jev` (v1.2) |
|---|---|---|
| **위젯 출력 보장** | 텍스트 출력 후 턴이 종료되어 위젯 누락 위험 | **원자적 단일 턴 결합(채팅 브리핑 + `ask_question` 동시 호출 강제)** |
| **빠른 일괄 진행** | 모든 문항을 매번 수동 선택해야 진행 가능 | **원클릭 `⚡ 바쁠 때 전체 옵션 A(Jev 1위) 일괄 진행` 패스트트랙** |
| **선택지 영구 보존** | 답변 제출 즉시 미선택 옵션 접힘 | **채팅 본문 선제 브리핑 + `decision_records.md` 이중 기록** |
| **추천 신뢰도 및 모델** | 단순 `(Recommended)` 표기 | **Jev `jev-1.16.0` LTSafe 사전 평가(보정 확률 %, 신뢰도 점수)** |
| **Plan Mode 호환성** | 쓰기 차단과 충돌 시 파이프라인 멈춤 | **Plan Mode 중 질문 수렴 우선, 실행 단계 진입 즉시 아티팩트 일괄 기록** |
| **사후 대안 탐색** | 결과물 불만족 시 이전 분기 추적 불가 | **What-If 가상 시뮬레이션 및 특정 분기 즉시 롤백(Fork)** |

---

## 2. 표준 실행 파이프라인 (Execution Pipeline v1.2)

```mermaid
flowchart TD
    REQ["1. 인터뷰 요청 수신 (/grill-me-jev)"] --> FAST_CHECK{"--fast 또는 모두 옵션 A?"}
    FAST_CHECK -- Yes --> JEV_FAST["2a. typesafe_evaluate 일괄 평가 (jev-1.16.0)"]
    JEV_FAST --> APPLY_A["전체 문항 옵션 A 자동 확정"]
    APPLY_A --> RECORD_SYNC["decision_records.md 일괄 기록"]

    FAST_CHECK -- No --> JEV_EVAL["2b. typesafe_evaluate 일괄 사전 평가<br/>(Speculative Fan-out, 1위 = 옵션 A 정렬)"]
    JEV_EVAL --> ATOMIC_TURN["3. 원자적 단일 턴 동시 실행<br/>(채팅 Q1~QN 전체 브리핑 + ask_question 1문항 호출)"]
    ATOMIC_TURN --> USER_PICK{"4. 사용자 선택 결과"}
    USER_PICK -- "⚡ 일괄 옵션 A 진행" --> RECORD_SYNC
    USER_PICK -- "개별 옵션 선택" --> NEXT_Q{"잔여 질문 존재?"}
    NEXT_Q -- Yes --> ATOMIC_NEXT["다음 문항 1개 ask_question 호출<br/>(잔여 문항 일괄 옵션 A 포함)"]
    ATOMIC_NEXT --> USER_PICK
    NEXT_Q -- No --> RECORD_SYNC

    RECORD_SYNC --> BUILD_PROD["5. 최종 결과물(코드 또는 설계서) 생성"]
    BUILD_PROD --> WHAT_IF["6. What-If 대안 시뮬레이션 및 롤백 안내"]
```

---

## 3. 선택지 위젯 누락 방지 3대 강제 규격 (Must-Follow)

과거 질문 선택지 위젯(`ask_question`)이 간헐적으로 뜨지 않던 원인을 해결하기 위해 아래 3가지 규칙을 반드시 준수한다.

1. **원자적 단일 턴 결합 (`Atomic Same-Turn Coupling`)**:
   - 채팅 본문의 `[Jev Decision Guide]` 전체 후보군 브리핑 텍스트와 `ask_question` 도구 호출은 **반드시 동일한 모델 응답 턴 안에서 동시에 전송**한다.
   - 질문 안내문이나 선택지 목록만 채팅 텍스트로 출력하고 `ask_question` 호출 없이 턴을 끝내는 행위를 전면 금지한다.
2. **Plan Mode 안전 순서 (`Plan Mode Safe Ordering`)**:
   - Plan Mode에서는 `typesafe_evaluate`와 `ask_question`은 즉시 동작하지만 `write_file`은 제한된다.
   - 인터뷰 진행 중에는 `write_file`이나 `exit_plan_mode`를 먼저 부르지 않고, `typesafe_evaluate` ➔ `(동일 턴) 채팅 전체 브리핑 + ask_question` 순으로 사용자 선택을 먼저 마친다.
   - 사용자 선택이 끝난 직후(Plan Mode 해제 후 실행 단계 첫 스텝 또는 실행 모드 즉시) `decision_records.md`를 생성한다.
3. **엄격한 JSON 스키마 준수**:
   - `typesafe_evaluate`의 `choice` 질문 `criteria`는 배열이 아닌 **의미 있는 영문 스네이크 케이스 키를 가진 JSON 객체(Dictionary)**로 전달한다. 배열 전달 시 `HTTP 422 dict_type` 오류가 발생한다.
   - `ask_question`의 `options` 배열은 번호나 `'Other'` 없이 120자 이내 1줄 요약 문자열로 작성하며, 상세 장점과 트레이드오프는 채팅 마크다운 본문에만 서술한다.

---

## 4. 바쁠 때 원클릭 `전체 옵션 A 일괄 진행` 규격

사용자가 모든 질문을 일일이 고르지 않고 한 번의 클릭으로 즉시 본 작업을 시작할 수 있도록 다음 규격을 적용한다.

### 1단계: Jev `jev-1.16.0` 일괄 평가 및 옵션 A 고정
- `typesafe_evaluate` 호출 시 `Q1 ~ QN` 질문을 한 번에 묶어 병렬 평가(`Speculative Fan-out`)한다.
- Context Rot 방지를 위해 `state`에는 전체 대화 대신 목표, 제약 조건, 기술 스택만 담은 경량 JSON 객체를 보낸다. 중요 판단은 선택지 순서를 뒤집은 교차 질문(`_rev`)을 병렬 추가해 편향을 보정한다.
- 각 질문의 **Jev 보정 확률 1위 최우선 추천안을 반드시 `옵션 A` 자리에 배치**한다.

```json
{
  "model": "jev-1.16.0",
  "state": {
    "project": "ST Trading Platform",
    "goal": "투자자와 운영사 실시간 정산 시연",
    "constraints": "데모 발표 시간 3분, 가독성 최우선"
  },
  "questions": {
    "q1_ui_persona": {
      "type": "choice",
      "instructions": "데모 목표와 제약 조건에 가장 적합한 화면 구성을 선택하십시오.",
      "criteria": {
        "dual_view": "2단 듀얼 뷰: 투자자 MTS와 증권사 포털을 나란히 배치해 실시간 동기화 시연",
        "single_mobile": "모바일 단독 뷰: 투자자 화면에만 집중해 직관성 극대화",
        "single_portal": "사내 포털 단독 뷰: 증권사 정산 흐름에만 집중"
      }
    },
    "q2_storyline": {
      "type": "choice",
      "instructions": "시연 시나리오의 시간 흐름으로 가장 효과적인 구성을 선택하십시오.",
      "criteria": {
        "full_lifecycle": "전주기 압축 스토리: 청약 입금부터 분기 배당 정산까지 전체 흐름 시연",
        "subscription_only": "단기 청약 집중형: 청약 신청 및 배정 확인 구간만 집중 시연"
      }
    }
  }
}
```

### 2단계: 동일 턴 채팅 브리핑 + `ask_question` 1문항 호출
- 채팅 본문에는 **`Q1 ~ QN` 전체 질문의 옵션 A, B, C 상세 내용과 Jev 보정 확률**을 먼저 모두 출력해, 사용자가 `옵션 A`의 내용을 한눈에 검토하고 일괄 진행 여부를 결정할 수 있게 한다.
- `ask_question` 위젯은 다중 문항 제출 지연을 막기 위해 **1회 1문항(`questions` 배열 길이 1)**으로 호출하며, 전체 문항이 2개 이상(`N >= 2`)이면 `Q1` 위젯의 두 번째 항목에 일괄 진행 선택지를 필수 포함한다.

```json
{
  "questions": [
    {
      "question": "Q1/Q4. 고객 사용 시점을 어떤 화면 중심으로 재현할까요? (전체 옵션 A 내용은 위 브리핑 참고)",
      "options": [
        "(Recommended) [Jev 78%] 옵션 A: 2단 듀얼 뷰 (투자자 MTS + 증권사 포털 실시간 연동)",
        "⚡ [바쁠 때 일괄 진행] Q1~Q4 모든 질문을 '옵션 A(Jev 최우선 추천)'로 일괄 선택 후 즉시 진행",
        "[Jev 22%] 옵션 B: 투자자 모바일 MTS 단독 뷰 (엔드유저 여정 집중)"
      ],
      "is_multi_select": false
    }
  ]
}
```

- **분기 처리 규칙**:
  - **일괄 진행 선택 시**: 잔여 질문(`Q2 ~ QN`) 위젯을 띄우지 않고 즉시 `Q1 ~ QN` 전체를 각 문항의 `옵션 A`로 확정한다.
  - **개별 옵션 선택 시**: 다음 문항 `Qk` 위젯을 호출하며, 마지막 문항이 아닌 경우(`1 < k < N`) `"⚡ [남은 질문 일괄 진행] Q{k}~Q{N} 모두 '옵션 A'로 선택 후 즉시 진행"` 선택지를 함께 제공한다.
  - **명령어 단축키**: 사용자가 `/grill-me-jev --fast` 또는 `"모두 옵션 A"`로 요청하면 질문 위젯 대기 없이 곧바로 전 문항을 `옵션 A`로 확정해 진행한다.

### 3단계: `decision_records.md` 일괄 영구 기록
선택이 확정된 직후(일괄 선택 포함) 아티팩트 디렉토리에 `decision_records.md`를 생성하거나 갱신한다.

```markdown
# 🏛️ Architecture Decision Records (Grill-Me Jev)

- 적용 모델: `jev-1.16.0` (LTSafe)
- 선택 모드: 일괄 옵션 A 패스트트랙 (또는 문항별 수동 선택)

| 번호 | 질문 | 최종 채택 (Selected) | 검토된 미선택 대안 (Unselected Alternatives) | Jev 평가 및 채택 사유 |
|:---:|:---|:---|:---|:---|
| **Q1** | 화면 페르소나 | **옵션 A: 2단 듀얼 뷰** (78%) | • 옵션 B: 투자자 단독 뷰 (22%)<br/>• 옵션 C: 사내 포털 단독 뷰 (0%) | 실시간 청약 및 정산 동기화 체감 효과 극대화 |
| **Q2** | 시나리오 범위 | **옵션 A: 전주기 라이프사이클** (85%) | • 옵션 B: 단기 청약 집중형 (15%) | 분기 배당 정산 매력을 포함한 전주기 검증 |
```

---

## 5. What-If 대안 탐색 및 분기 롤백 가이드

최종 결과물 생성이 끝나면 하단에 미채택 대안(`옵션 B`, `옵션 C`)을 골랐을 때의 가상 변화와 롤백 안내를 반드시 제시한다.

```markdown
---
### 🔮 What-If 대안 시뮬레이션 (Alternative Exploration)
앞선 의사결정에서 다른 선택지를 골랐다면 산출물이 다음처럼 달라진다.

1. **Q1에서 '옵션 B: 투자자 단독 뷰'를 선택했을 경우**:
   - 화면 분할 상태 동기화 코드가 제외되어 초기 구현 복잡도가 낮아지고 모바일 집중도가 높아진다.
   - 반면 운영자 정산 승인 흐름은 별도 화면이나 설명으로 보완해야 한다.
2. **Q2에서 '옵션 B: 단기 청약 집중형'을 선택했을 경우**:
   - 배당 정산 계산 로직이 빠져 전체 흐름이 단순해진다.

> 💡 **분기 재설정(Rollback & Fork) 안내**:
> 방향을 바꾸려면 **"Q1을 옵션 B로 바꿔서 다시 만들어줘"**라고 입력한다. 해당 분기점으로 즉시 롤백해 새 대안으로 재구현한다.
```
