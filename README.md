# 🔥 grill-me-jev (v1.2)

> **TypeSafe AI (`jev-1.16.0` LTSafe) 결합형 차세대 의사결정 수렴 스킬**  
> *“선택지 위젯은 반드시 뜨고, 바쁠 땐 원클릭으로 전체 옵션 A를 확정하며, 탈락한 대안은 영구 보존된다.”*

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)
[![Platform: Antigravity](https://img.shields.io/badge/Platform-Google%20Antigravity-4285F4.svg)](https://antigravity.google)
[![Model: TypeSafe Jev](https://img.shields.io/badge/Model-Jev%201.16.0%20LTSafe-0866F5.svg)](https://typesafe.ai)
[![Version: 1.2.0](https://img.shields.io/badge/Release-v1.2.0-green.svg)](https://github.com/snowd-zk/grill-me-jev)

---

## 💡 탄생 배경 및 v1.2 업그레이드 핵심

Google Antigravity의 내장 `/grill-me` 인터뷰는 설계 구체화에 유용하지만 실무 적용 시 구조적 한계가 있었다. `grill-me-jev` v1.2는 기존 문제뿐 아니라 실사용 중 발견된 **선택지 위젯 간헐 누락 문제**와 **다문항 선택 피로도**까지 해결한다.

- **선택지 위젯 누락 원천 차단**: 과거 버전에서는 채팅 브리핑 텍스트를 출력하고 턴이 종료되거나 Plan Mode의 파일 쓰기 제한과 순차 지침이 충돌해 `ask_question` 위젯이 뜨지 않는 사례가 간헐적으로 발생했다. v1.2는 **원자적 단일 턴 결합(Atomic Same-Turn Coupling)**과 **Plan Mode 안전 순서**를 강제해 위젯 호출을 100% 보장한다.
- **바쁠 때 원클릭 전체 옵션 A 패스트트랙**: 모든 문항(`Q1~QN`)의 Jev 보정 확률 1위 추천안을 `옵션 A`로 정렬하고, 첫 질문 위젯에 **`⚡ [바쁠 때 일괄 진행] Q1~QN 모든 질문을 '옵션 A'로 일괄 선택 후 즉시 진행`** 항목을 탑재했다. 클릭 1회 또는 `/grill-me-jev --fast` 명령으로 즉시 본 작업에 착수한다.
- **미선택 대안 이중 영구 보존 (`Double Archiving`)**: `ask_question` 제출 후 접히는 미선택 대안을 채팅 본문 전체 브리핑과 `decision_records.md` 아티팩트 표에 모두 보존한다.
- **Jev `jev-1.16.0` LTSafe 엔진 적용**: 2026년 12월 출시된 최초 장기 지원(24개월 보장) 모델 `jev-1.16.0` 규격, `Choice` 객체 `criteria` 강제(`HTTP 422` 방지), Context Rot 방지 및 Speculative Fan-out 일괄 평가를 반영했다.
- **What-If 대안 시뮬레이션 및 분기 롤백**: 결과물 생성 완료 직후 미채택 대안(`옵션 B/C`)을 골랐을 때의 가상 변화 요약과 특정 분기 재설정(Fork) 안내를 제공한다.

---

## ✨ 버전별 기능 비교

| 비교 항목 | 기존 내장 `/grill-me` (V1) | `grill-me-jev` v1.1 | `grill-me-jev` **v1.2 (최신)** |
|---|---|---|---|
| **위젯 출력 보장** | 텍스트 출력 후 턴 종료 위험 | 순차 지침으로 간헐 누락 가능 | **원자적 단일 턴 결합 + Plan Mode 안전 순서** |
| **빠른 일괄 진행** | 문항마다 수동 클릭 필요 | 문항마다 수동 클릭 필요 | **원클릭 `⚡ 전체 옵션 A` + `--fast` 단축 실행** |
| **미선택 옵션 보존** | 제출 즉시 UI에서 접힘 | 채팅 본문 + `decision_records.md` | **채팅 Q1~QN 일괄 브리핑 + `decision_records.md`** |
| **TypeSafe Jev 모델** | 미지원 | `jev-1.13.0` | **`jev-1.16.0` LTSafe (24개월 지원, 스키마 검증)** |
| **사후 대안 탐색** | 단방향 진행 | What-If + 분기 롤백 | **What-If + 분기 롤백(Fork & Re-generate)** |

---

## 🏗️ 시스템 아키텍처 (Workflow Pipeline v1.2)

```mermaid
flowchart TD
    REQ["1. 인터뷰 요청 (/grill-me-jev)"] --> FAST_CHECK{"--fast 또는 모두 옵션 A?"}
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

    RECORD_SYNC --> BUILD_PROD["5. 최종 구현물(코드 또는 설계서) 생성"]
    BUILD_PROD --> WHAT_IF["6. What-If 대안 시뮬레이션 및 롤백 안내"]
```

---

## 🚀 빠른 시작 (Quick Start)

### 방법 1. 원클릭 cURL 설치 (추천)

터미널에서 아래 명령어를 실행하면 사용자의 Antigravity 전역 환경에 즉시 설치된다:

```bash
curl -fsSL https://raw.githubusercontent.com/snowd-zk/grill-me-jev/main/install.sh | bash
```

### 방법 2. Git Clone 후 모드별 설치

```bash
git clone https://github.com/snowd-zk/grill-me-jev.git
cd grill-me-jev

# 전역 설치 (~/.gemini/config/) - 모든 프로젝트에서 사용 가능
./install.sh

# 또는 현재 작업 폴더(.agents/)에만 로컬 설치
./install.sh --workspace

# 또는 플러그인 번들 형태로 설치
./install.sh --plugin
```

---

## ⚙️ 사전 준비 (Prerequisites)

`grill-me-jev` v1.2는 TypeSafe AI의 **`jev-1.16.0` LTSafe** 모델을 기본 사용한다:

1. **TypeSafe API 키 발급**: [typesafe.ai](https://typesafe.ai)에서 API 키를 발급받는다.
2. **환경변수 등록**: `~/.gemini/.env` 또는 프로젝트 루트의 `.env` 파일에 추가한다:
   ```env
   TYPESAFE_API_KEY=your_typesafe_api_key_here
   # 선택: 기본 모델 버전 고정 (미설정 시 typesafe_mcp v2.2.0 기본값 jev-1.16.0 사용)
   TYPESAFE_DEFAULT_MODEL=jev-1.16.0
   ```
3. **MCP 서버 확인**: Antigravity 설정에 `typesafe-ai` MCP 서버(`typesafe_evaluate` 도구)가 등록되어 있어야 한다. `jev-1.16.0`은 2026-12-31(UTC)까지 출시 기념 50% 할인 요율(`$0.021 / 1M` 입력 토큰, 출력 토큰 무료)이 적용되며 이후 표준 요율(`$0.042 / 1M`)이 적용된다.

---

## 📋 사용 시나리오 예시 (Walkthrough)

### Step 1. 인터뷰 시작
Antigravity 채팅창에서 원하는 모드로 호출한다:
```text
/grill-me-jev 새로운 결제 시스템 아키텍처를 설계해줘
```
또는 바쁜 일정에서 즉시 Jev 최우선 추천안으로 진행하려면 다음과 같이 입력한다:
```text
/grill-me-jev --fast 새로운 결제 시스템 아키텍처를 설계해줘
```

### Step 2. 동일 턴 전체 브리핑 + 원클릭 위젯 호출
에이전트는 `ask_question` 위젯을 띄우는 **같은 턴**에 `Q1~QN` 전체 문항의 옵션 A/B/C와 Jev 보정 확률을 먼저 출력한다. 사용자는 각 문항의 `옵션 A` 내용을 확인한 뒤, 첫 위젯에서 **한 번의 클릭**으로 전체 일괄 진행을 고를 수 있다:

> ### 📋 [Q1~Q3 전체 후보군 사전 브리핑 (`jev-1.16.0`)]
> - **Q1. 결제 트랜잭션 정산 아키텍처**
>   - **옵션 A (Jev 82% 추천)**: Kafka 이벤트 드리븐 비동기 정산 — 장점: 고트래픽 수용 및 장애 격리 / 고려사항: 브로커 운영 공수
>   - **옵션 B (18%)**: RDBMS 동기 트랜잭션 정산 — 장점: 신속한 프로토타입 / 고려사항: 스파이크 시 커넥션 고갈
> - **Q2. 장애 복구 및 재시도 전략**
>   - **옵션 A (Jev 91% 추천)**: 지수 백오프 + DLQ 격리 — 장점: 중복 결제 차단 및 자동 복구 / 고려사항: DLQ 관제 화면 필요
>   - **옵션 B (9%)**: 수동 관리자 재처리 — 장점: 구현 단순 / 고려사항: 운영 인력 개입 지연

위 브리핑과 함께 나타나는 `ask_question` 위젯 구성:
1. `(Recommended) [Jev 82%] 옵션 A: Kafka 이벤트 드리븐 비동기 정산`
2. `⚡ [바쁠 때 일괄 진행] Q1~Q3 모든 질문을 '옵션 A(Jev 최우선 추천)'로 일괄 선택 후 즉시 진행`
3. `[Jev 18%] 옵션 B: RDBMS 동기 트랜잭션 정산`

### Step 3. 실시간 의사결정 레코드 (`decision_records.md`) 기록
선택이 완료되면 아티팩트 창에 전체 질문, 최종 채택안, 미선택 대안이 영구 기록된다:

| 번호 | 질문 | 최종 채택 (Selected) | 검토된 미선택 대안 (Unselected Alternatives) | Jev 평가 및 채택 사유 |
|:---:|:---|:---|:---|:---|
| **Q1** | 정산 아키텍처 | **옵션 A: Kafka 비동기 정산** (82%) | • 옵션 B: RDBMS 동기 정산 (18%) | 고트래픽 안정성 확보를 위해 Kafka 채택 |
| **Q2** | 장애 복구 전략 | **옵션 A: 지수 백오프 + DLQ** (91%) | • 옵션 B: 수동 관리자 재처리 (9%) | 중복 결제 차단 및 무인 복구 지원 |

### Step 4. What-If 대안 시뮬레이션 및 롤백 (`Fork & Re-generate`)
결과물 생성이 끝나면 채택하지 않은 대안을 골랐을 때의 가상 시뮬레이션을 제시한다:

> ### 🔮 What-If 대안 시뮬레이션
> 1. **Q1에서 '옵션 B: RDBMS 동기 정산'을 선택했을 경우**:
>    - 메시지 브로커 설정이 빠져 초기 배포 파이프라인이 단순해진다.
>    - 단, 동시 접속 폭주 시 결제 대기열 지연 위험이 남는다.
>
> 💡 **분기 재설정 안내**:
> 방향을 바꾸려면 **"Q1을 옵션 B로 바꿔서 다시 만들어줘"**라고 입력한다. 해당 분기점으로 즉시 롤백해 재구현한다.

---

## 📁 파일 구조 (Repository Layout)

```text
grill-me-jev/
├── README.md               # 프로젝트 상세 설명서 (v1.2)
├── LICENSE                 # MIT License
├── install.sh              # 원클릭 자동 설치 스크립트
├── plugin.json             # Antigravity 플러그인 메타데이터 (v1.2.0)
├── rules/
│   └── grill_me_jev.md     # Antigravity 에이전트 실행 규칙
└── skills/
    └── grill-me-jev/
        └── SKILL.md        # grill-me-jev 스킬 전문 및 파이프라인 정의
```

---

## 🤝 기여 (Contributing)

이슈 제보와 PR을 환영한다. 새로운 시나리오 프롬프트나 Jev 평가 로직 개선 아이디어가 있다면 Pull Request를 제출한다.

---

## 📄 라이선스 (License)

이 프로젝트는 [MIT License](./LICENSE)를 따른다.
