<h1 align="center">Token Yugong 愚公 (토큰 우공)</h1>

<p align="center"><b>Claude Code와 Codex 사용 한도를 macOS 메뉴바에서 한눈에 봅니다.</b><br>
픽셀 아트 메뉴바 펫: 우공 할아버지가 토큰 한 삽씩 산을 옮깁니다.
5시간 한도만큼 지게가 차고, 다 쓰면 낮잠을 자고, 쓴 토큰만큼 산이 깎입니다.</p>

<p align="center">
  <a href="README.md">English</a> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.ja.md">日本語</a> · 한국어
</p>

<p align="center">
  <a href="https://github.com/s3onghyun/token-yugong/releases/latest"><img src="https://img.shields.io/github/v/release/s3onghyun/token-yugong?style=flat-square" alt="최신 릴리스"></a>
  <img src="https://img.shields.io/badge/macOS-13%2B%20·%20universal-0a0a0c?style=flat-square" alt="macOS 13+, universal">
  <a href="LICENSE"><img src="https://img.shields.io/badge/code-MIT-6e5aff?style=flat-square" alt="코드: MIT"></a>
  <img src="https://img.shields.io/badge/telemetry-none-2e8b57?style=flat-square" alt="텔레메트리 없음">
</p>

<p align="center"><img src="docs/hero.gif" width="584" alt="삽질하는 우공 할아버지, 지게가 차며 힘겨워하고, 한도에 닿아 낮잠 자는 동안 지수가 비웃고, 리셋 뒤 다시 시작하고, 까치가 새 칭호를 알리는 모습"><br>
<sub>앱의 그림 코드로 데모 데이터를 그린 장면입니다 (<code>YugongSheet --hero</code>).</sub></p>

**설치** (macOS 13 이상, Apple silicon·Intel): [Releases](https://github.com/s3onghyun/token-yugong/releases/latest)에서
`TokenYugong-<version>-macos-universal.zip`을 내려받아 풀고 `TokenYugong.app`을 응용 프로그램 폴더로 옮깁니다.
Homebrew로도 됩니다:

```sh
brew trust s3onghyun/tap        # 한 번만 (Homebrew 6.0 이상)
brew install --cask s3onghyun/tap/token-yugong
```

Developer ID로 서명되고 Apple 공증을 받아 다른 앱처럼 바로 열립니다([처음 실행](#처음-실행)).
그다음 [Claude Code를 연결](#claude-code-연결)합니다(스니펫 하나, Codex는 설정 없음).

## 무엇을 보여 주나

아흔 살에 한 삽씩 산을 옮기기 시작한 옛이야기 속 우공 할아버지가 Mac 메뉴바에 살면서
Claude Code 사용량을 보여 줍니다.

- **지게 = 5시간 한도.** 지게에 흙이 쌓입니다. 가득 차면 앉아서 낮잠을 자고, 메뉴바에는 다시
  퍼기까지 남은 시간이 나오며, 알림이 한 번 옵니다(풀릴 때도 한 번). 주간 한도를 다 쓰면 보름달
  아래에서 길게 쉽니다.

  ![5시간 한도(초승달)와 주간 한도(보름달)를 다 써서 쉬는 모습](docs/limit-reached-ko.png)

- **주간 한도만 있는 계정**(인증된 Ultra): 지게는 주간 한도이고, 그걸 다 써야만 쉽니다.
  오늘 몫(주간의 1/7, 덜 쓴 날은 이월)은 속도만 정해서, 넘으면 땀을 흘리며 천천히 하자고
  합니다. 없는 5시간 미터를 지어내지 않습니다.
- **삽질 속도**(RunCat식): 이 Mac에서 토큰이 빨리 나오면 빨리 파고, 조용하면 삽에 기대
  까치와 수다를 떨고, 리셋 전에 한도에 닿을 속도면 힘에 부쳐 합니다.
- **산**은 지금까지 쓴 모든 토큰만큼 깎입니다(이 Mac에만 저장). 산 하나를 다 옮기면 하늘이
  감동해 과아씨의 두 아들이 산을 업어 가는 짧은 장면이 나오고 다음 산이 나타납니다.
- **이야기 속 사람들.** 요금제를 바꾸거나 새 주가 시작되면 할머니가 와서 "그 흙은 다 어디다
  버리려고?" 하고 묻고(산이 절반 넘게 줄면 응원합니다), 한도를 다 쓰면 지수 영감이 와서 비웃고
  할아버지가 열자의 대답으로 받아칩니다.
- **식구.** 할아버지가 맡을 AI를 고릅니다(기본 Claude). 아들, 손주, 이웃집 아이도 다른 AI를
  하나씩 맡을 수 있습니다: Codex, Gemini CLI, OpenAI·DeepSeek API(한도 대신 월 예산). 기본으로
  손주가 Codex를 맡습니다. Gemini CLI는 Mac에 한도를 남기지 않고 DeepSeek은 잔액만 알려 줘서,
  이 둘은 언제나 모른다고 합니다.
- **칭호.** 옮긴 토큰만큼 칭호가 오릅니다. *삽 든 손주*(첫 한 시간)부터 *산을 옮긴 우공*(몇 달)까지,
  그리고 업적 몇 가지(7일 연속, 주간 한도 지키기, 하루에 AI 둘...). 까치가 픽셀 꽃가루와 함께
  소식을 물어 오고, 칭호 창에서 모두 보고 칭호 카드를 PNG로 저장할 수 있습니다(개인 정보 없음).
- **칭호 보상.** 칭호마다 장면에 하나씩 생기고 계속 남습니다. 나무 삽에 쇠날이 붙고, 이어서 청실 술,
  곡괭이, 삼태기, 발해 바다, 다랑이 밭, 우공네 초가집, 집안 깃발(농기), 상서로운 구름, 마지막엔 금빛 삽과
  탁 트인 길, 그리고 과아씨의 두 아들이 두 산을 지고 가는 마지막 장면(한 번). 다섯 개는 메뉴바에도
  보입니다. 설정 › *배경 소품 숨기기*를 켜면 할아버지 연장만 남습니다.

  ![칭호 보상 전과 후](docs/title-rewards.png)
- **모르면 모른다고 합니다.** Claude Code가 한도를 알려 주기 전에는 추측하지 않습니다.

메뉴바 캐릭터부터 팝오버 장면, 앱 아이콘까지 모두 픽셀 아트입니다.

## 설치

macOS 13 이상이 필요합니다.

### Homebrew

```sh
brew trust s3onghyun/tap        # 한 번만 (Homebrew 6.0 이상)
brew install --cask s3onghyun/tap/token-yugong
```

`brew update && brew upgrade --cask s3onghyun/tap/token-yugong`으로 업데이트합니다.

Homebrew 6.0부터 Homebrew 공식이 아닌 tap은 trust해야 쓸 수 있습니다. 그 전에 설치했다면 한 번만
`brew trust s3onghyun/tap`을 실행하세요. 하지 않으면 `brew upgrade`는 이 앱을 말없이 건너뛰고,
`brew upgrade --cask token-yugong`은 "untrusted tap" 에러를 냅니다.

### 앱 내려받기

1. 최신 [GitHub Release](https://github.com/s3onghyun/token-yugong/releases/latest)에서
   `TokenYugong-<version>-macos-universal.zip`과 `.sha256` 파일을 함께 내려받습니다.
2. 터미널에서 내려받은 파일을 확인합니다(`<version>`은 릴리스 버전으로 바꾸세요).

   ```sh
   shasum -a 256 -c TokenYugong-<version>-macos-universal.zip.sha256
   ```

3. ZIP 파일을 더블 클릭해 푼 다음 `TokenYugong.app`을 `/Applications`로 옮깁니다.

Yugong Pet 0.2.0을 쓰고 있었다면 종료한 뒤 `YugongPet.app`을 지우세요. 설정, 산, 칭호는 그대로
이어집니다(같은 설정 도메인). *로그인 시 열기*를 켜 두었다면 설정에서 한 번 껐다가 다시 켜세요.

### 처음 실행

0.3.3부터 릴리스는 Developer ID로 서명되고 Apple 공증(notarization)을 받아 티켓이 붙어(staple) 있어서
더블클릭으로 바로 열립니다. macOS가 인터넷에서 받은 앱을 열지 한 번 물을 수는 있습니다: **열기**를 누르세요.

<details>
<summary>0.3.2 이하 (공증 전)</summary>

이 버전들은 ad-hoc 서명만 되어 있어서 macOS가 한 번 묻습니다.

1. 앱을 엽니다. macOS가 확인할 수 없다고 하면 **완료**를 누릅니다.
2. **시스템 설정 → 개인정보 보호 및 보안**을 열고 아래로 내려 Token Yugong 옆의 **그래도 열기**를
   누른 뒤 Touch ID나 암호로 확인합니다.
3. macOS 13-14에서는 대신 앱을 Control-클릭하고 **열기**를 골라도 됩니다.

</details>

코드를 먼저 보고 싶다면 직접 빌드하세요(아래).

### 소스에서 빌드

로컬 빌드에는 Swift(Xcode 또는 Command Line Tools)가 필요합니다.

```sh
git clone https://github.com/s3onghyun/token-yugong.git && cd token-yugong
./scripts/bundle.sh            # build/TokenYugong.app 생성 (ad-hoc 서명; 릴리스는 공증됨)
open build/TokenYugong.app     # 먼저 /Applications로 옮겨도 됩니다
```

처음 실행하면 짧은 안내가 나옵니다(세 장, 30초쯤, 언제든 **건너뛰기**). 할아버지가 무엇을 보여 주는지,
Claude Code 상태줄을 잇는 **연결하기**(아래), 설정이 어디 있는지 알려 줍니다. 설정 › *사용법과 Claude Code
연결…*로 다시 엽니다. 종료는 팝오버에서 합니다.

번들 없이 `swift run -c release TokenPet`으로도 돌릴 수 있습니다(이때는 알림과 로그인 시
열기가 없습니다).

## Claude 한도: 우공이 Claude Code에 묻습니다

우공은 수정하지 않은 Claude Code에 한도를 묻습니다. 직접 입력할 수 있는 그 `/usage`입니다:

```sh
claude -p /usage --no-session-persistence --setting-sources project --strict-mcp-config --output-format stream-json --verbose
```

Claude Code가 함께 내보내는 구조화된 행(`usage_report.rate_limits.limits[]`: 5시간 `session` 행과
`weekly_all` 행, 각각 사용 %와 리셋 시각)만 읽고, 사람이 읽는 문구는 해석하지 않습니다. 이 명령은 AI 요청을
하지 않아 비용이 없습니다(`total_cost_usd: 0`). 세션을 남기지 않고, 사용자 설정·hook·MCP 서버를 불러오지 않으며,
우공 전용 빈 폴더(`~/Library/Application Support/TokenPet/claude-usage`)에서 실행합니다. 한 번 묻는 데 CPU 약
2초가 듭니다. 우공은 Claude 로그인 토큰을 읽지 않고 Anthropic 엔드포인트를 직접 부르지도 않습니다. Anthropic
약관은 수정하지 않은 Claude Code에 본인 구독으로 로그인하는 것은 허용하지만, 다른 도구가 Claude 자격 증명을
모으거나 중계하는 것은 허용하지 않습니다.

**왜 상태줄을 쓰지 않나.** Claude Code 상태줄은 세션의 마지막 응답 한도를 받지만, 계정 이름도 시각도 없습니다.
계정이 둘이면(예전 세션이 계속 도는 동안 `/login`, 또는 Max 요금제 두 개) 메뉴바 한 행에 두 계정 숫자가 번갈아
나왔습니다(0.2.x ~ 0.3.8). 계정을 추측하는 방법은 모두 어떤 조건에서 깨졌고, 0.3.8의 주간 리셋 시각도 두 계정이
같을 수 있어 마찬가지였습니다. 한 프로필의 답은 그 프로필 로그인의 것이라 더 추측할 것이 없습니다.

**얼마나 자주.** 일부러 드물게 묻습니다. 계정은 사용자의 것이고, 계속 찌르는 도구는 남용처럼 보일 수 있습니다.

| 언제 | 우공이 묻는 것 |
|---|---|
| 앱을 켤 때 | 프로필마다 한 번 |
| 팝오버를 열 때 | 최근 5분 안에 묻지 않은 프로필 |
| 백그라운드 | 30분마다, ±5분(무작위라 시각이 겹치지 않음). 설정 › *30분마다 Claude Code에 묻기*로 끕니다 |
| 입력할 때, 세션이 답할 때, Claude Code가 바쁠 때 | 묻지 않음 |
| Claude Code가 새 행 없이 답하거나(429/403 rate limit, 로그아웃, API 키) 이 버전이 읽지 못하는 출력을 낼 때 | 그 프로필은 1시간, 다음엔 2·4시간 … 최대 하루 쉽니다. 팝오버를 다시 열 때까지 백그라운드 새로고침도 건너뜁니다 |

묻는 사이에는 팝오버가 마지막 답을 그 나이와 함께 보여 줍니다("12분 전 물어봄"). 그래서 숫자는 최대 30분쯤
지난 것일 수 있고, 팝오버를 열면 다시 묻습니다. 우공이 읽지 못한 출력은 "모름"이지, 예전 숫자가 아닙니다.

**계정이 여러 개일 때.** 프로필 하나에는 로그인 하나가 있습니다. 기본 프로필은 `~/.claude`입니다. 다른 계정을
따로 `CLAUDE_CONFIG_DIR` 폴더(예: `~/.claude-work`)에 두고 쓴다면 설정 › 계정 › *Claude Code 프로필 폴더 추가*로
그 폴더를 넣으세요. 프로필마다 자기 행이 있고, 별명이 없으면 로그인한 이메일(그 프로필의 `.claude.json`)로
이름이 붙습니다. 할아버지가 볼 행을 고르세요. 한 프로필 안에서 `/login`하면 다음 답부터 새 계정의 것이고 새
이름으로 나옵니다. 한 프로필을 함께 쓰는 계정들은 한 번에 하나, 로그인된 계정만 보입니다.

## Claude Code 상태줄 (선택)

앱에는 필요 없습니다. **연결하기**는 Claude Code 상태줄에 할아버지 발자국(`🐾 5h 42%`, 그 세션의 숫자)을 띄웁니다.
브리지 스크립트는 Claude Code가 넘겨 주는 JSON에서 그 숫자를 출력할 뿐 아무것도 저장하지 않습니다.

**클릭 한 번:** 안내(또는 설정 › 사용법과 Claude Code 연결)에서 **연결하기**를 누르세요. 바뀔
`statusLine`을 먼저 보여 주고, 확인해야 씁니다. **명령 한 줄**(에이전트도 이걸 씁니다):

```sh
/Applications/TokenYugong.app/Contents/MacOS/TokenPet setup            # --dry-run 을 붙이면 보기만
/Applications/TokenYugong.app/Contents/MacOS/TokenPet setup --undo     # 되돌리기
```

어느 쪽이든 브리지를 `~/.claude/token-pet/`에 넣고 `~/.claude/settings.json`의 `statusLine` 키만
바꿉니다. 나머지 바이트는 그대로이고, 백업은 `~/.claude/token-pet/settings.json.<시각>.bak`에 남고(나만 읽을 수 있고, 최근 세 개만 둡니다),
다시 실행해도 바뀌는 게 없고, 심볼릭 링크는 링크로 남습니다. 이미 쓰던 상태줄은 살려 둡니다:
`sh ~/.claude/token-pet/statusline-bridge.sh --chain '<원래 명령>'`이 되어 같은 입력을 받고, 화면에는
원래 출력이 그대로 나옵니다. `--undo`는 원래 명령을 돌려놓습니다. 이 Mac에 Claude Code가
없으면(`~/.claude` 없음) 그렇다고 알려 주고 아무것도 쓰지 않습니다.

직접 하고 싶다면 **스니펫 복사**로 브리지와 아래 내용을 클립보드에 받아 `~/.claude/settings.json`
맨 바깥 객체에 붙여 넣으세요.

```json
"statusLine": {
  "type": "command",
  "command": "sh ~/.claude/token-pet/statusline-bridge.sh"
}
```

(직접 하면서 상태줄이 이미 있다면: `"command": "sh ~/.claude/token-pet/statusline-bridge.sh --chain '<원래 명령>'"`)

**명령줄.** `TokenPet status [--json]`은 상태줄 연결 여부와, 앱이 할아버지가 보는 프로필에 대해 저장한 마지막 `/usage` 답을 보여 주고(Claude Code에 직접 묻지는 않음),
`TokenPet setup [--undo] [--dry-run] [--json]`은 위의 연결입니다. `--json`이면 키가 고정된 JSON 객체
하나를 출력합니다(`result`, `before`, `after`, `backup`; `claude.connection`,
`claude.reading.five_hour.used_percentage` 등). 오류는 stderr에 쉬운 말로, 종료 코드 1, 그리고
`{"error": "no_claude" | "unreadable_settings" | "unknown_status_line" | "no_bridge" | "write_failed"}`로 나옵니다.

브리지는 `jq`가 있으면 쓰고(macOS 15부터 기본 포함), 없으면 `plutil`을 씁니다.
Codex는 설정할 것이 없습니다. Codex 기록(`~/.codex/sessions`)에 한도가 들어 있습니다.
Gemini CLI도 설정할 것이 없습니다(`~/.gemini/tmp`에서 토큰을 읽음).

**API 예산.** OpenAI API는 설정 › 식구에서 누군가에게 OpenAI를 맡기고, 월 예산(USD)을 넣고
**관리자(Admin) 키**를 붙여 넣습니다(OpenAI는 비용을 관리자 키에만 알려 줍니다). 미터는 이번 달
쓴 돈 ÷ 예산이고 15분마다 묻습니다. DeepSeek은 API 키를 넣으면 잔액이 보입니다. DeepSeek은 쓴
돈을 알려 주지 않아서 미터는 "모름"입니다. 키는 로그인 키체인에만 저장됩니다. 앱이 네트워크를
쓰는 건 이 두 경우와 새 버전 확인과 업데이트 내려받기(아래)뿐입니다.

## 우공 창

메뉴바의 할아버지를 누르면 팝오버가 열립니다. 장면, 산, 모든 미터가 여기 있습니다. 새로고침 옆 ⌄ 버튼(더 보기)을
누르면 칭호, 숫자의 출처, Claude 계정, 삽질 속도, 화면 공유 설정이 나오고, 펼친 상태는 기억됩니다.
처음 실행하면 한 번 "우공을 눌러 보세요"라고 알려 줍니다. 팝오버의 **창으로 보기**를 누르면 같은
장면이 따로 창으로 떠서 바탕화면에 계속 둘 수 있습니다.

![우공 창](docs/yugong-window.png)

끌어서 어디든(세로 모니터 같은 다른 화면도) 옮기고, 모서리를 끌어 크기를 바꾸면 비율을 지키며
커지고 작아집니다. 제목 막대의 ⋯ 단추(또는 오른쪽 클릭)로 작게·보통·크게, *간단히*(장면과 상태 한 줄만), 보통 창·*항상 위에*·
*바탕화면에 두기*(모든 앱 창 아래, 모든 Space에), 불투명도를 고릅니다. Esc나 닫기 단추로 닫습니다.
크기, 위치, 위·아래 설정, 불투명도는 기억하고, 그 화면이 없어졌으면 주 화면에 다시 나타납니다. 설정 ›
*앱이 열릴 때 우공 창도 열기*(기본 꺼짐)를 켜면 실행할 때, *로그인할 때 열기*와 함께면 로그인할 때
열립니다. 창이 닫혀 있거나 가려져 있으면 장면을 그리지 않습니다(CPU 0).

## 메뉴바가 꽉 찼을 때

macOS는 메뉴바에 자리가 없는 아이콘을 말없이 숨기거나 카메라 노치 뒤에 둡니다. 할아버지는
이것을 알아채고 알림으로 한 번 알린 뒤 작은 떠 있는 창으로 옮겨 옵니다(메뉴바의 두 배 크기 할아버지와
숫자. 누르면 그 화면에 팝오버가 열리고, 끌어서 옮기고, 오른쪽 클릭으로 우공 창 열기나 숨기기). 설정 › 작은 창: *메뉴바가 꽉 찼을 때*(기본), *항상*, *끔*. 앱을 다시 열면
언제든 나타납니다. 팝오버로, 또는 메뉴바에 자리가 없고 작은 창도 꺼져 있으면 우공 창으로요.

## 설정

팝오버의 톱니바퀴: 언어(시스템, English, 한국어, 日本語, 简体中文. 재시작 없이 바로 바뀜), 메뉴바 숫자(사용한 %, 리셋까지 남은 시간,
리셋 시각, 없음)와 그 옆 할아버지 보이기, 식구(누가 어떤 AI를 맡나, OpenAI 예산, API 키), 작은 창, 로그인할 때
열기(기본 꺼짐, 직접 켤 때만), 앱이 열릴 때 우공 창도 열기, 새 버전 확인, 사용법 안내. 모두 UserDefaults 도메인 `TokenPet`에 저장되고
`defaults delete TokenPet`으로 산 진행까지 초기화됩니다.

일본어·중국어 문구는 AI의 도움을 받은 번역이라 고쳐 주시면 반갑습니다(문구마다 `L.t(en, ko, ja, zh)`
호출 하나이고, 번역이 빠지거나 다른 문자로 쓰이면 `./test.sh`가 실패합니다).

## 새 버전 알림

앱은 하루 한 번 GitHub에 최신 릴리스를 묻습니다. `api.github.com/repos/s3onghyun/token-yugong/releases/latest`
에 HTTPS GET 하나를 보내고, 머리글은 `User-Agent: TokenYugong/<버전>`, `Accept`, 고정값 `Accept-Language: en`
뿐이며 쿠키·캐시를 쓰지 않습니다. 사용자나 사용량에 관한 정보는 보내지 않고 텔레메트리도 없습니다.
새 버전이 나오면 팝오버에 **업데이트**, **릴리스 페이지**, **이 버전 건너뛰기**가 있는 줄이 보이고,
그 버전마다 알림이 한 번 옵니다. **업데이트**를 누르기 전에는 아무것도 내려받지 않습니다. 누르면
`github.com/s3onghyun/token-yugong/releases/download/v<버전>/`에서 그 릴리스의 ZIP을 받아 임시 폴더에 풀고,
같은 번들 ID의 Token Yugong인지, 정확히 그 버전인지, 지금 앱과 같은 Developer ID 팀의 유효한 서명인지(`codesign --verify`),
공증을 받았는지(`spctl --assess`) 확인한 뒤 지금 실행 중인 자리의 앱과 바꾸고 다시 엽니다. 직접 빌드한 앱(ad-hoc 서명)은
서명만 확인합니다. 중간에 실패하면 지금 앱은 그대로 남습니다. Homebrew로 설치했다면
대신 `brew upgrade --cask s3onghyun/tap/token-yugong`과 복사 버튼을 보여 줍니다(Homebrew 기록이 어긋나지
않게). 앱을 바꿀 수 없는 위치(쓰기 권한이 없는 폴더)라면 릴리스 페이지에서 받아 [설치](#설치)처럼 바꿔 주세요. 설정 › *새 버전 확인 (하루 한 번)*으로 끄고, *지금 확인*으로 바로 묻습니다.

## 개인정보

Token Yugong은 이 Mac의 파일을 읽고, 모든 것을 이 Mac에만 둡니다. 계정, 분석, 텔레메트리가 없습니다.

| 읽는 것 | 이유 |
|---|---|
| 프로필마다 실행하는 `claude -p /usage`([위](#claude-한도-우공이-claude-code에-묻습니다)) | Claude 공식 한도: 5시간·주간 사용 %, 리셋 시각 |
| 각 프로필의 `.claude.json`(`oauthAccount.emailAddress`만) | 그 프로필 행의 이름 |
| Claude Code 세션 로그(`~/.claude/projects`) | 할아버지의 속도와 산에 쓰는 토큰 수 |
| `~/.codex/sessions` | Codex 자신의 한도와 토큰 수 |
| `~/.gemini/tmp` | Gemini CLI 토큰 수 |

- **네트워크:** 우공 자신은 Anthropic에 연결하지 않습니다. `/usage`를 위해 실행하는 `claude`가 평소의 Claude Code처럼
  연결합니다(최근에 받아 둔 값이 있으면 묻지 않고 그것으로 답하기도 합니다). 그 밖에는 하루 한 번 새 버전 확인(GitHub releases API에 GET 하나, 끌 수 있음), **업데이트**를 누를 때의 릴리스 ZIP, 키를 넣은
  경우에만 15분마다 OpenAI 비용 API 또는 DeepSeek 잔액 API.
- **키**는 로그인 키체인에만 저장합니다.
- **설정과 기록**(산, 칭호)은 이 Mac의 UserDefaults 도메인 `TokenPet`에만 있고,
  `defaults delete TokenPet`으로 지웁니다. `/usage` 답마다(프로필, %, 리셋 시각. 이메일 없음)
  `~/Library/Application Support/TokenPet/claude-readings.log`(512 KB 파일 최대 두 개)에 남겨
  숫자가 이상할 때 따라가 볼 수 있습니다. 언제든 지워도 됩니다.
- 앱은 **연결하기**를 눌렀을 때(바뀔 내용을 보여 준 뒤)나 `TokenPet setup`을 실행했을 때만
  `~/.claude/settings.json`을 고치고, 그때도 `statusLine`만 백업과 함께 바꿉니다. `TokenPet setup --undo`로 되돌립니다.

## 숫자가 할아버지가 되는 방법

모든 규칙은 [LOGIC.md](LOGIC.md) 한 장에 있고 규칙마다 단위 테스트가 있습니다(`./test.sh`).
요약하면 공식 한도만 쓰고, 리셋 시각이 지나면 새 구간으로 보고, 주간 전용 계정의 하루 몫은
저장 상태 없이 계산하므로 재시작이나 여러 Mac에서도 같은 답이 나옵니다.

## 개발용

`swift run -c release TokenPet`의 플래그와 `TOKENPET_PREFS`는 [README.md](README.md#for-development)에 있습니다.
캐릭터 시트: `swift run -c release YugongSheet <폴더> [--scenes] [--family] [--visitors] [--rewards]`.
`--social`은 `docs/social-preview.png`를, `--hero`는 `docs/hero.gif`의 프레임을 그립니다(GIF로 묶는
ffmpeg 명령은 [README.md](README.md#for-development)).

기여 방법: [good first issue](https://github.com/s3onghyun/token-yugong/issues?q=is%3Aopen+label%3A%22good+first+issue%22)에서 하나 골라 댓글로 맡겠다고 남기면 메인테이너가 배정해 드려요.
테스트: `./test.sh`(macOS), `cargo test --manifest-path desktop/core/Cargo.toml`(데스크톱 베타).
Mac이 없어도 번역, 문서, 데스크톱 베타는 어느 OS에서나 할 수 있고, CI가 포크를 포함한 모든 PR에서
macOS 테스트를 돌려요(처음 기여하는 분의 CI는 메인테이너 승인 후 시작). 자세한 내용은 [CONTRIBUTING.md](CONTRIBUTING.md).

메뉴에서 의견 보내기: 팝오버의 말풍선 버튼(또는 작은 창 오른쪽 클릭) › **의견 보내기…**를 누르면 브라우저에 내용이 채워진 GitHub 이슈나 s3onghyun.hong@gmail.com 앞 이메일이 열려요. 앱이 직접 보내는 것은 없어요.

## 라이선스

- 앱 코드(`Package.swift`, `Sources/`, `bridge/`, `scripts/`, `Tests/`): MIT, [LICENSE](LICENSE).
- 우공 할아버지와 `assets/` 아래 전부(그리고 `docs/`의 그림처럼 거기서 만든 이미지)는 MIT 라이선스에
  포함되지 **않습니다**: 모든 권리 보유, 개인 사용 허락.
  [assets/LICENSE.md](assets/LICENSE.md), [assets/PROVENANCE.md](assets/PROVENANCE.md) 참고.

[변경 기록](CHANGELOG.md)
