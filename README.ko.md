# AgentOffice 에이전트오피스

[English](README.md) | **한국어**

[![App Store](https://img.shields.io/badge/App_Store-AgentOffice-0D96F6?logo=apple)](https://apps.apple.com/app/id6831552997)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**Claude Code와 Codex 세션이 일하는 모습을 Mac과 iPhone에서 픽셀 아트 사무실로 보여 줍니다.**

코딩 세션 하나가 직원 한 명이 됩니다. 도구를 쓸 때마다 직원이 그 일을 하는 방으로 이동합니다.
세션이 승인을 기다리면 직원이 손을 들기 때문에, 누가 일하고 있는지, 누가 나를 기다리는지, 누가 일을 마쳤는지 한눈에 알 수 있습니다.

| 2D 평면도 | 3D 건물 | 3D 층 |
|---|---|---|
| ![2D 평면도](docs/images/floor-plan.png) | ![단면으로 본 건물](docs/images/building.png) | ![3D로 본 한 층](docs/images/floor-3d.png) |

> AgentOffice는 개인이 만든 독립 프로젝트입니다. Anthropic 또는 OpenAI가 만들거나 제휴하거나 보증한 앱이 아닙니다.

## 주요 기능

- **프로젝트마다 한 층.** 세션은 실행 중인 폴더별로 묶입니다. 층 목록에서 층마다 누가 일하고 있는지 볼 수 있습니다.
- **일에 따라 방을 옮깁니다.** 직원은 지금 쓰는 도구에 맞는 방으로 가구를 피해 걸어갑니다.

  | 방 | 도구 |
  |---|---|
  | 자료실 | Read, Grep, Glob |
  | 개발실 | Edit, Write |
  | 서버실 | Bash |
  | 정보검색실 | WebSearch, WebFetch |
  | 회의실 | 계획 세우기, 할 일 목록, 서브에이전트 시작 |
  | 탕비실 | 답변을 마친 뒤 휴식 |
  | 업무 공간 | 그 밖의 모든 일 |

- **앱에서 권한 요청에 답할 수 있습니다.** 세션이 도구 사용 허락을 구하면, 실행할 명령과 함께 사무실 위와 알림으로 질문이 뜹니다. 앱이나 iPhone에서 허용 또는 거부를 누르거나, 평소처럼 터미널에서 답하면 됩니다. 먼저 답한 쪽이 적용됩니다.
- **설정 전에 미리 볼 수 있습니다.** Mac 설정 안내와 iPhone 시작 안내에서 가상의 작업으로 움직이는 사무실을 보여 줍니다. 미리보기 내용은 기기 밖으로 나가지 않습니다.
- **상태를 한눈에.** 머리 위 꼬리표에 *일하는 중*, *기다리는 중*, *쉬는 중*이 표시됩니다. 승인을 기다리는 직원은 손을 듭니다.
- **상주하는 팀원.** 직접 만든 서브에이전트는 부서별 유니폼을 입고 자기 책상에 앉아 있습니다. 일을 받으면 같은 캐릭터가 회의실에서 브리핑을 받고, 일하러 갔다가, 자리로 돌아옵니다.
- **2D 또는 3D.** 위에서 내려다본 평면도와 단면으로 자른 건물 중에서 고를 수 있습니다. 층을 누르면 3D로 열리고, 드래그해서 돌리고 두 손가락으로 확대할 수 있습니다.
- **iPhone 앱.** Mac이 간단한 요약을 사용자의 비공개 iCloud 데이터베이스로 보내면, iPhone 앱이 같은 사무실을 보여 줍니다. Mac이 꺼져 있으면 알려 줍니다.
- **폴더를 따라갑니다.** 프로젝트 폴더 이름을 바꾸면 층 이름도 바뀌고, 폴더를 지우면 층도 닫힙니다.
- **영어와 한국어 지원.**

## 작동 방식

```
Claude Code / Codex ──hook──▶ JSON Lines 파일 ──▶ Mac 앱 ──CloudKit (요약만)──▶ iPhone 앱
```

1. AgentOffice [플러그인](https://docs.claude.com/en/docs/claude-code/plugins)이 Claude Code에 [hook](https://docs.claude.com/en/docs/claude-code/hooks)을 추가하고, 같은 플러그인이 Codex에도 추가합니다. 이벤트가 생길 때마다 [`agentoffice-event.sh`](plugin/scripts/agentoffice-event.sh)가 실행되어 그 세션의 파일에 한 줄을 덧붙입니다.
2. Mac 앱이 그 폴더를 읽고 각 세션이 어디서 무엇을 하는지 파악해 사무실을 그립니다.
3. Mac 앱이 직원별 요약을 사용자의 **비공개** CloudKit 데이터베이스에 올립니다.
4. iPhone 앱이 그 요약을 읽어 같은 사무실을 그립니다. 보기 전용입니다.

## 개인정보 보호

AgentOffice는 *어떤 종류의 일*을 하고 있는지만 보여 주고, 작업 내용 자체는 보여 주지 않도록 만들었습니다.

- hook은 정해진 항목만 기록합니다. 이벤트 이름, 앱(Claude Code 또는 Codex), 세션 ID, 도구 이름, 서브에이전트 종류, 프로젝트 **폴더 이름**, 시각입니다.
- 프롬프트, 도구 입력값, 명령어 내용, 파일 내용, 전체 경로는 **절대** 기록하지 않습니다.
- 권한 요청만 예외입니다. 질문이 열려 있는 동안에는 안전하게 판단할 수 있도록 해당 명령이나 파일을 보여 줍니다. 사용자 본인만 볼 수 있고, 답하는 즉시 삭제됩니다. iPhone으로 보낼 때는 명령을 종단 간 암호화해 비공개 iCloud 데이터베이스에 저장하므로 Apple도 읽을 수 없습니다. 알림 자체에는 직원 이름과 도구 이름만 나옵니다.
- 이벤트 파일은 Mac에만 있고, 사용자 본인만 읽을 수 있습니다(`600`).
- iCloud에는 직원별 이름, 층, 방, 상태, 역할, 마지막 활동 시각, 그리고 명령이 종단 간 암호화된 열린 권한 요청만 비공개 데이터베이스로 올라갑니다.
- Mac 앱은 App Sandbox 안에서 실행되며 사용자가 고른 폴더만 씁니다.
- iPhone 앱이 Mac으로 보내는 것은 허용 또는 거부 답변뿐입니다.
- 자세한 내용: [개인정보 처리방침](https://yujeongleeeee.github.io/AgentOffice/privacy-ko)

## 요구 사항

- Mac 앱은 macOS 26, iPhone 앱은 iOS 26
- [Claude Code](https://docs.claude.com/en/docs/claude-code/overview), [Codex](https://developers.openai.com/codex), 또는 둘 다
- iPhone 앱을 쓰려면 두 기기 모두 같은 iCloud 계정에 로그인

## 시작하기

1. **플러그인 설치.** Claude Code에서 다음을 실행합니다.
   ```
   /plugin install agentoffice --marketplace YUJEONGLEEEEE/AgentOffice
   ```
   Claude Code 2.1.275보다 이전 버전에서는 마켓플레이스를 먼저 추가합니다.
   ```
   /plugin marketplace add YUJEONGLEEEEE/AgentOffice
   /plugin install agentoffice@agentoffice
   ```
   그다음 `/reload-plugins`를 실행하거나 새 세션을 시작합니다. 이벤트 폴더는 첫 이벤트가 생길 때 만들어집니다.

   Codex는 터미널에서 다음을 실행합니다.
   ```
   codex plugin marketplace add YUJEONGLEEEEE/AgentOffice && codex plugin add agentoffice@agentoffice
   ```
   그다음 Codex를 시작합니다. 새 hook을 검토하라고 물으면 신뢰를 선택합니다. Codex는 신뢰한 hook만 실행합니다. 나중에 `/hooks`에서 신뢰할 수도 있습니다.
2. **앱 받기.** [App Store의 AgentOffice](https://apps.apple.com/app/id6831552997). 무료로 한 번 받으면 iPhone 앱과 Mac 앱을 모두 쓸 수 있습니다.
3. **AgentOffice 폴더 선택.** 처음 실행하면 설정 안내가 단계별로 도와줍니다. `~/Library/Application Support/AgentOffice`를 고르면 됩니다. 안내는 **도움말 > AgentOffice 설정 안내**에서 다시 열 수 있습니다.

플러그인을 업데이트하려면 `/plugin`을 실행하고 **Installed**를 엽니다. 삭제하려면 `claude plugin uninstall agentoffice@agentoffice`를 실행합니다. 이벤트 파일은 직접 지울 때까지 이벤트 폴더에 남아 있습니다.

## 사용 기술

Swift 6, AppKit, UIKit, SpriteKit, RealityKit, SwiftUI, CloudKit, Swift Testing. 가구를 피해 가는 길은 보행 격자 위에서 A\* 탐색으로 찾습니다.

앱 소스 코드는 비공개입니다. 이 저장소에는 Claude Code와 Codex용 플러그인, 개인정보 처리방침, 이 안내서가 있습니다.

## 로드맵

- [x] 서명·공증된 Mac 다운로드를 GitHub Releases에 배포
- [x] hook을 설치해 주는 Claude Code 플러그인
- [x] Mac 앱 설정 안내
- [x] Claude Code 없이도 볼 수 있는 설정 안내 속 사무실 미리보기
- [x] Mac과 iPhone에서 권한 요청에 답하기, 알림 포함
- [x] App Store에 iPhone 앱 출시
- [x] 같은 App Store 페이지에 Mac 앱 출시
- [x] Codex 지원
- [ ] 더 많은 코딩 에이전트 지원

## 라이선스

이 저장소의 플러그인은 [MIT](LICENSE) 라이선스를 따릅니다.
