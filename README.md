# 🔥 grill-me-jev (v1.1)

> **TypeSafe AI (Jev System One: `jev-1.13.0`) 결합형 차세대 의사결정 수렴 스킬**  
> *“LLM이 질문을 던지고, Jev가 0.3초 만에 판단하며, 탈락한 선택지는 영구 보존된다.”*

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)
[![Platform: Antigravity](https://img.shields.io/badge/Platform-Google%20Antigravity-4285F4.svg)](https://antigravity.google)
[![Model: TypeSafe Jev](https://img.shields.io/badge/Model-Jev%201.13.0-0866F5.svg)](https://typesafe.ai)
[![Version: 1.1.0](https://img.shields.io/badge/Release-v1.1.0-green.svg)](https://github.com/snowd-zk/grill-me-jev)

---

## 💡 탄생 배경 (Why grill-me-jev?)

Google Antigravity의 내장 `/grill-me` 인터뷰는 아키텍처 설계와 기능 명세를 구체화하는 데 유용하지만, 실제 프로젝트 진행 시 **3가지 치명적인 한계**가 존재했습니다:

```
[ 기존 grill-me의 문제점 ]
1. 🌫️ 옵션 소멸 (Option Amnesia): 질문에 답하고 나면 선택된 1개만 남고, 고민했던 다른 대안들은 UI에서 완전히 사라짐.
2. ❓ 근거 없는 추천: 단순 '(Recommended)' 텍스트만 붙어 있어, 기술적 트레이드오프나 신뢰도를 알 수 없음.
3. 🔒 롤백 불가: 결과물이 만족스럽지 않을 때, "앞에서 다른 대안을 골랐다면?"을 확인하거나 되돌릴 방법이 없음.
```

**`grill-me-jev`**는 이 문제를 해결하기 위해 고안된 **차세대 인터랙티브 설계 수렴 스킬**입니다.

---

## ✨ 핵심 차별점 & 주요 기능 (v1.1 업데이트 반영)

| 비교 항목 | 기존 내장 `/grill-me` (V1) | 🔥 `grill-me-jev` (V2 / v1.1) |
|---|---|---|
| **미선택 옵션 보존** | 제출 즉시 접히거나 증발 | **채팅창 선제 브리핑 + `decision_records.md` 아티팩트 영구 기록 (Double Archiving)** |
| **추천 근거 & 객관성** | 주관적 `(Recommended)` 표기 | **TypeSafe Jev (`jev-1.13.0`) 0.3초 평가 (보정 확률 %, 신뢰도 점수)** |
| **성능 & 효율 최적화** | 단일 질문 턴마다 LLM 재추론 | **Context Rot 방지(정제된 State 주입) & 추론적 팬아웃(Speculative Fan-out 일괄 패킹)** |
| **사용자 고민 경감** | 트레이드오프 파악 어려움 | **[Jev Decision Guide] 카드 (장단점·리스크 3줄 브리핑)** |
| **사후 대안 탐색** | 단방향 진행 (되돌리기 불가) | **What-If 가상 시뮬레이션 & 특정 분기 즉시 롤백 (Fork & Re-generate)** |

---

## 🏗️ 시스템 아키텍처 (Workflow Pipeline)

```mermaid
flowchart TD
    Q_START["1. 인터뷰 질문 & 후보군(A, B, C) 도출"] --> JEV_CALL["2. typesafe_evaluate MCP 백그라운드 호출 (0.3s)<br/>(Jev 1.13: 보정 확률 %, 신뢰도, 트레이드오프 평가)"]
    JEV_CALL --> PRE_PRINT["3. 채팅창에 [Jev 의사결정 가이드] 선제 출력<br/>(모든 후보 옵션 영구 보존 카드)"]
    PRE_PRINT --> ARTIFACT["4. decision_records.md 아티팩트 실시간 생성/동기화"]
    ARTIFACT --> MODAL["5. ask_question 위젯 호출 (Jev 추천 확률 반영)"]
    MODAL --> USER_PICK["6. 사용자 선택 및 제출"]
    USER_PICK --> RECORD_UPDATE["7. 아티팩트 갱신: [채택안 vs 탈락 대안 트레이드오프]"]
    RECORD_UPDATE --> HAS_MORE{"다음 질문 존재?"}
    HAS_MORE -- Yes --> Q_START
    HAS_MORE -- No --> BUILD["8. 최종 구현물 (코드/설계서) 생성"]
    BUILD --> WHAT_IF["9. What-If 대안 시뮬레이션 카드 & 분기 롤백(Fork) 안내"]

    style JEV_CALL fill:#E7F3FF,stroke:#0866F5,stroke-width:2px,color:#101B2F
    style PRE_PRINT fill:#FFFFFF,stroke:#0866F5,color:#101B2F
    style WHAT_IF fill:#E7F3FF,stroke:#0649C8,stroke-width:2px,color:#101B2F
```

---

## 🚀 빠른 시작 (Quick Start)

### 방법 1. 원클릭 cURL 설치 (추천)

터미널에서 아래 한 줄 명령어를 실행하면 사용자의 Antigravity 전역 환경에 즉시 설치됩니다:

```bash
curl -fsSL https://raw.githubusercontent.com/snowd-zk/grill-me-jev/main/install.sh | bash
```

### 방법 2. Git Clone 후 설치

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

`grill-me-jev`는 TypeSafe AI의 **Jev (System One: `jev-1.13.0`)** 초고속 모델을 사용합니다:

1. **TypeSafe API 키 발급**: [typesafe.ai](https://typesafe.ai)에서 API 키를 발급받습니다.
2. **환경변수 등록**: `~/.gemini/.env` 또는 프로젝트 루트의 `.env` 파일에 추가합니다:
   ```env
   TYPESAFE_API_KEY=your_typesafe_api_key_here
   ```
3. **MCP 서버 확인**: Antigravity 설정에 `typesafe-ai` MCP 서버가 등록되어 있어야 합니다 (`typesafe_evaluate` 도구).

---

## 📋 사용 시나리오 예시 (Walkthrough)

### Step 1. 인터뷰 시작
Antigravity 채팅창에서 아래와 같이 입력합니다:
```
/grill-me-jev
```
또는
```
새로운 결제 시스템 아키텍처를 grill-me-jev로 검토해줘
```

### Step 2. 채팅창 선제 브리핑 (Double Archiving)
`ask_question` 팝업이 뜨기 전, 마크다운 본문에 모든 선택지와 Jev 평가 결과가 선제 출력되어 **나중에도 사라지지 않습니다**:

> ### 📋 [Q1. 결제 트랜잭션 정산 아키텍처]
> ⚡ **Jev System 1 판단 가이드 (jev-1.13.0)**:
> - **옵션 A (Jev 82% 추천)**: Kafka 기반 이벤트 드리븐 비동기 정산
>   - *장점*: 초당 수만 건의 결제 트래픽 수용 및 장애 격리 우수
>   - *트레이드오프*: 파이프라인 모니터링 인프라 구축 공수 필요
> - **옵션 B (18%)**: RDBMS 기반 동기 트랜잭션 정산
>   - *장점*: 1차 프로토타입 구현 신속, 정합성 보장 용이
>   - *트레이드오프*: 트래픽 스파이크 시 DB 커넥션 풀 고갈 위험

### Step 3. 실시간 의사결정 레코드 (`decision_records.md`) 누적
인터뷰가 진행되는 동안 우측 아티팩트 창에 모든 질문과 탈락한 대안들이 누적 기록됩니다:

| 번호 | 질문 | 최종 채택 (Selected) | 검토된 대안 (Unselected Alternatives) | Jev 평가 & 채택 사유 |
|:---:|:---|:---|:---|:---|
| **Q1** | 정산 아키텍처 | **Kafka 비동기 정산** (82%) | • RDBMS 동기 정산 (18%) | 고트래픽 안정성 확보를 위해 Kafka 채택 |

### Step 4. What-If 대안 시뮬레이션 & 롤백 (Fork & Re-generate)
결과물 생성이 완료되면, 채택되지 않았던 대안을 골랐을 때의 가상 시뮬레이션이 제공됩니다:

> ### 🔮 What-If 대안 시뮬레이션
> 만약 1번 질문에서 **[B: RDBMS 동기 정산]**을 골랐다면?
> - 메시지 브로커 설정 코드가 생략되어 배포 파이프라인이 60% 단순해졌을 것입니다.
> - 단, 동시 접속 폭주 시 결제 대기열 지연 리스크가 잔존합니다.
>
> 💡 **분기 재설정 안내**:  
> 결과물을 변경하고 싶으시다면 언제든 **"Q1을 RDBMS 정산으로 바꿔서 다시 만들어줘"**라고 요청하세요. 해당 노드로 즉시 롤백하여 재구현합니다.

---

## 📁 파일 구조 (Repository Layout)

```
grill-me-jev/
├── README.md               # 프로젝트 상세 설명서 (v1.1)
├── LICENSE                 # MIT License
├── install.sh              # 원클릭 자동 설치 스크립트
├── plugin.json             # Antigravity 플러그인 메타데이터 (v1.1.0)
├── rules/
│   └── grill_me_jev.md     # Antigravity 에이전트 실행 규칙
└── skills/
    └── grill-me-jev/
        └── SKILL.md        # grill-me-jev 스킬 전문 및 파이프라인 정의
```

---

## 🤝 기여 (Contributing)

이슈 제보 및 PR은 언제나 환영합니다!
새로운 시나리오 프롬프트나 Jev 평가 로직에 대한 아이디어가 있다면 자유롭게 Pull Request를 제출해 주세요.

---

## 📄 라이선스 (License)

이 프로젝트는 [MIT License](./LICENSE)를 따릅니다.
