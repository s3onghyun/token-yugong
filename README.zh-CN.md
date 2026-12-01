<h1 align="center">Token Yugong 愚公</h1>

<p align="center"><b>在 macOS 菜单栏一眼看清 Claude Code 和 Codex 的用量额度。</b><br>
一只像素风菜单栏宠物：愚公爷爷一个 token 一个 token 地移山。背架随 5 小时额度慢慢装满，额度用完他就打盹，每用掉一个 token，山就矮一点。</p>

<p align="center">
  <a href="README.md">English</a> · 简体中文 · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a>
</p>

> 本文为 AI 辅助翻译，欢迎指正（提 Issue 或 PR）。

<p align="center">
  <a href="https://github.com/s3onghyun/token-yugong/releases/latest"><img src="https://img.shields.io/github/v/release/s3onghyun/token-yugong?style=flat-square" alt="最新版本"></a>
  <img src="https://img.shields.io/badge/macOS-13%2B%20·%20universal-0a0a0c?style=flat-square" alt="macOS 13+，通用二进制">
  <a href="LICENSE"><img src="https://img.shields.io/badge/code-MIT-6e5aff?style=flat-square" alt="代码：MIT"></a>
  <img src="https://img.shields.io/badge/telemetry-none-2e8b57?style=flat-square" alt="无遥测">
</p>

<p align="center"><img src="docs/hero.gif" width="584" alt="愚公爷爷在挖土，背架快满时越挖越吃力，到了额度就打盹、智叟在一旁嘲笑，重置后重新开工，喜鹊送来新称号"><br>
<sub>由应用自身的代码用演示数据绘制（<code>YugongSheet --hero</code>）。</sub></p>

**安装**（macOS 13+，Apple 芯片或 Intel）：从 [Releases](https://github.com/s3onghyun/token-yugong/releases/latest) 下载 `TokenYugong-<version>-macos-universal.zip`，解压后把 `TokenYugong.app` 移到“应用程序”文件夹。也可以用 Homebrew：

```sh
brew trust s3onghyun/tap        # 只需一次（Homebrew 6.0+）
brew install --cask s3onghyun/tap/token-yugong
```

应用使用 Developer ID 签名并经过 Apple 公证，可以像其他应用一样直接打开（见[首次启动](#首次启动)）。
然后[连接 Claude Code](#连接-claude-code)（一段配置即可；Codex 无需设置）。

## 能看到什么

愚公爷爷出自《列子·汤问》里那个年近九十、一锹一锹搬走大山的老人。他住在你的 Mac 菜单栏里，替你显示 Claude Code 的用量：

- **背架就是你的 5 小时额度。** 土在他的木背架里越堆越高。装满后他就坐下打盹，菜单栏开始倒计时到重置，并发一条通知（重置时再发一条）。每周额度用完时，他会在满月下歇上很久。

  ![5 小时额度用完后的休息（弯月）和每周额度用完后的休息（满月）](docs/limit-reached.png)

- **只有每周额度的账号**（已在 Ultra 账号上验证）：背架代表每周额度，只有用完时他才打盹。今天的合理份额（一周的 1/7，没用完的天数会累积下来）决定他的节奏：超过份额他就冒汗，劝你慢一点。绝不会凭空编出一个 5 小时额度表。
- **挖土速度**（RunCat 式）：本机 token 流得越快，他挖得越快；安静时就倚着铁锹和喜鹊聊天；快撞上额度时他会挖得很吃力。
- **大山**随你累计用掉的全部 token（保存在本机）慢慢变矮。搬走一整座山就感动了上天：夸娥氏二子把山背走，接着是下一座山。
- **故事的其余部分。** 你更换套餐时、以及新的一周开始时，他的老伴会过来问这么多土往哪儿放（山搬走一半时还会给他加油）；额度用完时智叟会来嘲笑，爷爷照《列子》里的话回答他。
- **一家人。** 你可以选择爷爷看管哪个 AI（默认 Claude）。儿子、孙子和邻家小孩可以各看管另一个：Codex、Gemini CLI，或 OpenAI / DeepSeek API（用月度预算代替额度）。孙子默认看管 Codex。
- **没有数据就不猜。** 在 AI 报告额度之前，看管它的人会说不知道。Gemini CLI 不在 Mac 上记录额度，DeepSeek 只报告余额，所以对这两个他会一直说不知道。
- **称号。** 你搬运的每个 token 都会累积成等级，从*拿铲的孙子*（第一个小时）到*移山的愚公*（要几个月），另有几个成就（连挖七天、一整周守住额度、一天用两个 AI……）。喜鹊会带着像素彩纸来报喜；称号窗口列出全部称号，还能保存一张可分享的称号卡（PNG，不含个人数据）。
- **称号奖励。** 每个称号都会给画面添一样东西，并且一直留着：木铲换上铁刃，然后是流苏、镐、筐、渤海、梯田、自家的茅屋、家里的旗子、祥云，最高处是金铲、一条畅通的大路，以及只播放一次的终场：夸娥氏二子把两座山都背走。其中五样也会出现在菜单栏里。设置 › *隐藏背景小物件* 只保留爷爷自己的工具。

  ![每个称号奖励的前后对比](docs/title-rewards.png)

全部都是像素画：菜单栏图标、弹出面板里的场景和应用图标。

## 安装

需要 macOS 13 或更高版本。

### Homebrew

```sh
brew trust s3onghyun/tap        # 只需一次（Homebrew 6.0+）
brew install --cask s3onghyun/tap/token-yugong
```

用 `brew update && brew upgrade --cask s3onghyun/tap/token-yugong` 更新。

从 Homebrew 6.0 起，非官方 tap 必须先信任（trust）才能使用。如果你在那之前安装过，请运行一次 `brew trust s3onghyun/tap`；否则 `brew upgrade` 会悄悄跳过这个应用，`brew upgrade --cask token-yugong` 会报 "untrusted tap" 错误。

### 下载应用

1. 从最新的 [GitHub Release](https://github.com/s3onghyun/token-yugong/releases/latest) 下载 `TokenYugong-<version>-macos-universal.zip` 及对应的 `.sha256` 文件。
2. 在“终端”中校验下载的文件（把 `<version>` 换成发布的版本号）：

   ```sh
   shasum -a 256 -c TokenYugong-<version>-macos-universal.zip.sha256
   ```

3. 双击 ZIP 解压，然后把 `TokenYugong.app` 移到 `/Applications`。

从 Yugong Pet 0.2.0 升级？先退出它并删除 `YugongPet.app`；设置、大山和称号都会保留（设置域相同）。如果之前开启了*登录时打开*，请在设置里把它关掉再打开一次。

### 首次启动

从 0.3.3 起，发布版使用 Developer ID 签名、经过 Apple 公证并附上了公证票据（staple），双击即可打开。macOS 最多会询问一次是否打开从互联网下载的应用：点 **打开**。

<details>
<summary>0.3.2 及更早版本（未公证）</summary>

这些版本只做了 ad-hoc 签名，所以 macOS 会询问一次：

1. 打开应用。macOS 提示无法验证它，点 **完成**（Done）。
2. 打开 **系统设置 → 隐私与安全性**，向下滚动，点 Token Yugong 旁边的 **仍要打开**（Open Anyway），再用 Touch ID 或密码确认。
3. 在 macOS 13–14 上，也可以按住 Control 点按应用，选择 **打开**。

</details>

想先看看代码？可以自己构建（见下文）。

### 从源码构建

本地构建需要先安装 Swift 工具链（Xcode 或 Command Line Tools），然后：

```sh
git clone https://github.com/s3onghyun/token-yugong.git && cd token-yugong
./scripts/bundle.sh            # builds build/TokenYugong.app (ad-hoc signed; releases are notarized)
open build/TokenYugong.app     # or move it to /Applications first
```

首次启动会显示一份简短的使用说明（三页，约 30 秒，随时可以**跳过**）：爷爷显示什么、用于 Claude Code 状态栏的**连接**按钮（见下文）、设置在哪里。设置 › *使用说明与 Claude Code 连接…* 可以再次打开。要退出时，在弹出面板里退出。

也可以不打包直接运行：`swift run -c release TokenPet`（这样没有通知，也不能登录时打开）。

## Claude 额度：愚公去问 Claude Code

愚公向未经修改的 Claude Code 询问你的额度，就是你自己也能输入的那个 `/usage`：

```sh
claude -p /usage --no-session-persistence --setting-sources project --strict-mcp-config --output-format stream-json --verbose
```

它只读取 Claude Code 输出的结构化行（`usage_report.rate_limits.limits[]`：5 小时的 `session` 行和 `weekly_all` 行，各自带已用百分比和重置时间），从不解析给人看的文字。这条命令不发 AI 请求，不花钱（`total_cost_usd: 0`）；它不保留会话，不加载用户设置、hook 或 MCP 服务器，并在愚公专用的空文件夹（`~/Library/Application Support/TokenPet/claude-usage`）里运行。每次询问约耗 2 秒 CPU。愚公从不读取你的 Claude 登录令牌，也从不自己调用 Anthropic 的接口。Anthropic 的条款允许用自己的订阅登录未经修改的 Claude Code，但不允许其他工具收集或转发你的 Claude 凭据。

**为什么不用状态栏。** Claude Code 的状态栏拿到的是会话最后一次响应的额度，但没有账号名，也没有时间。有两个账号时（旧会话还在运行时执行 `/login`，或两个 Max 套餐），菜单栏的一行会轮流显示两个账号的数字（0.2.x 到 0.3.8）。每一种猜账号的办法都会在某种情况下失效，0.3.8 的每周重置时间也一样，因为两个账号可能相同。一个配置文件的回答属于该配置文件登录的账号，没有什么需要猜的。

**多久问一次。** 刻意少问：账号是你的，一个不停戳接口的工具可能被当成滥用。

| 何时 | 愚公询问 |
|---|---|
| 应用启动时 | 每个配置文件一次 |
| 打开弹出窗口时 | 最近 5 分钟内没问过的配置文件 |
| 后台 | 每 30 分钟，前后浮动 5 分钟（随机，询问不会对齐到整点）。设置 › *每 30 分钟询问 Claude Code* 可关闭 |
| 你在输入、会话在回复、Claude Code 正忙 | 从不 |
| Claude Code 回答里没有新的行（429/403 限流、已退出登录、API 密钥），或输出是这个版本读不懂的 | 该配置文件暂停 1 小时，之后 2、4 小时……最长一天；在你再次打开弹出窗口前，后台刷新也会跳过它 |

两次询问之间，弹出窗口显示上一次的回答及其时间（“12 分钟前询问”），所以数字最多可能是半小时前的；打开弹出窗口会再问一次。读不懂的输出就是“不知道”，绝不会显示旧数字。

**多个账号。** 一个配置文件只有一个登录。默认配置文件是 `~/.claude`。如果你把另一个账号放在它自己的 `CLAUDE_CONFIG_DIR` 文件夹里（例如 `~/.claude-work`），请在 设置 › 账号 › *添加 Claude Code 配置文件夹* 中加入该文件夹。每个配置文件一行，没有昵称时用登录的邮箱（来自该配置文件的 `.claude.json`）命名；选出爷爷要看的那一行。在某个配置文件里 `/login` 之后，它的下一次回答就是新账号的，并以新名字显示。共用一个配置文件的多个账号一次只能看到一个：当前登录的那个。

## Claude Code 状态栏（可选）

应用不需要它。**连接** 会在 Claude Code 状态栏里显示爷爷的爪印（`🐾 5h 42%`，该会话自己的数字）：桥接脚本只是从 Claude Code 传来的 JSON 中打印这个数字，什么也不保存。

**一键：** 在使用说明（或 设置 › 使用说明）里点 **连接**。应用会先展示修改前后的 `statusLine`，你同意后才写入。**一条命令**（智能体也用它）：

```sh
/Applications/TokenYugong.app/Contents/MacOS/TokenPet setup            # --dry-run 只看不改
/Applications/TokenYugong.app/Contents/MacOS/TokenPet setup --undo     # 撤销
```

两种方式都会把桥接脚本复制到 `~/.claude/token-pet/`，并且只改 `~/.claude/settings.json` 里的 `statusLine` 键：其余字节保持不变，备份放在 `~/.claude/token-pet/settings.json.<时间>.bak`（只有你自己能读，只保留最新的三个），再运行一次不会有任何改动，符号链接仍是符号链接。已有的状态栏会保留：它变成 `sh ~/.claude/token-pet/statusline-bridge.sh --chain '<原来的命令>'`，收到同样的输入，显示的仍是它原来的输出；`--undo` 会还原原来的命令。这台 Mac 上没有 Claude Code（没有 `~/.claude`）时，它会直接告诉你，什么也不写。

想手动设置？**复制代码片段** 会复制桥接脚本，并把下面这段放进剪贴板，粘贴到 `~/.claude/settings.json` 的最外层对象中：

```json
"statusLine": {
  "type": "command",
  "command": "sh ~/.claude/token-pet/statusline-bridge.sh"
}
```

（手动设置且已有状态栏时：`"command": "sh ~/.claude/token-pet/statusline-bridge.sh --chain '<原来的命令>'"`）

**命令行。** `TokenPet status [--json]` 显示状态栏是否已连接，以及应用为爷爷所看配置文件保存的最近一次 `/usage` 回答（它自己不会去问 Claude Code）；`TokenPet setup [--undo] [--dry-run] [--json]` 就是上面的连接。加 `--json` 时输出一个键名固定的 JSON 对象（`result`、`before`、`after`、`backup`；`claude.connection`、`claude.reading.five_hour.used_percentage` 等）；错误用平实的话写到 stderr，退出码 1，并输出 `{"error": "no_claude" | "unreadable_settings" | "unknown_status_line" | "no_bridge" | "write_failed"}`。

桥接脚本有 `jq` 时用 `jq`（macOS 15+ 自带），否则用 `plutil`。
Codex 无需设置：它自己的日志（`~/.codex/sessions`）里就带有额度。Gemini CLI 也不需要（从 `~/.gemini/tmp` 读取它的 token）。

**API 预算。** OpenAI API：在 设置 › 家人 中给某个成员选 OpenAI，填入以美元计的月度预算，并粘贴一个 **管理员密钥**（Admin key；OpenAI 只向管理员密钥报告费用）。额度表就是本月花费 ÷ 预算，每 15 分钟查询一次。DeepSeek：粘贴 API 密钥即可看到余额；DeepSeek 不报告花费，所以它的额度表显示“不知道”。密钥只存进登录钥匙串。这两项加上更新检查与下载（见下文），是应用仅有的联网场景。

## 愚公窗口

点击菜单栏里的爷爷会打开弹出面板：场景、大山和所有额度表。“刷新”旁边的 ⌄ 按钮（更多）会展开称号、数字来源、Claude 账号、挖土速度和屏幕共享设置，展开状态会被记住。首次启动时会提示一次（“点一下爷爷看看”）。弹出面板里的 **窗口** 按钮会在独立窗口中打开同一个场景，一直留在桌面上：

![愚公窗口](docs/yugong-window.png)

可以拖到任意位置（包括另一块显示器，竖屏也行），拖动角落可以调整大小：内容会等比缩放。标题栏里的 ⋯ 按钮（或右键）可以选择小、中、大，*精简*（只显示场景和状态一行），普通窗口、*始终置顶*或*放在桌面上*（在所有应用窗口之下，出现在每个空间），以及不透明度。按 Esc 或关闭按钮可隐藏。大小、位置、层级和不透明度都会被记住；如果原来的显示器不在了，它会回到主屏幕。设置 › *应用启动时同时打开愚公窗口*（默认关闭）会在启动时打开它；同时开了*登录时打开*的话，登录时也会打开。窗口关闭或被遮住时，场景停止绘制（不占 CPU）。

## 菜单栏满时

macOS 会悄悄隐藏放不下的菜单栏图标，或把它们藏到摄像头刘海后面。爷爷会察觉到，发一次通知告诉你，然后搬进一个浮动小窗口（爷爷是菜单栏里的两倍大，带着数字；单击会在那块显示器上打开弹出面板，可以拖到任意位置，右键可打开愚公窗口或隐藏小窗口）。设置 › 小窗口：*菜单栏满时*（默认）、*始终*或*从不*。再次打开应用总能把他叫出来：打开弹出面板；如果菜单栏没有位置且小窗口已关闭，就打开愚公窗口。

## 设置

弹出面板里的齿轮按钮：语言（跟随系统、English、한국어、日本語、简体中文；即时切换，无需重启）、菜单栏数字（已用百分比、距重置、重置时间或无）以及数字旁是否显示爷爷、家人（每位成员看管哪个 AI、OpenAI 预算、API 密钥）、小窗口、登录时打开（默认关闭，只能手动开启）、启动时打开愚公窗口、更新检查，以及使用说明。所有设置都存放在 UserDefaults 域 `TokenPet` 中；`defaults delete TokenPet` 会全部重置，包括大山。

日文和中文文本是 AI 辅助翻译，欢迎指正（每条字符串是一个 `L.t(en, ko, ja, zh)` 调用，缺少翻译或用错文字时 `./test.sh` 会失败）。

## 更新

应用每天向 GitHub 查询一次最新版本：向 `api.github.com/repos/s3onghyun/token-yugong/releases/latest` 发一个 HTTPS GET，只带 `User-Agent: TokenYugong/<version>`、`Accept` 和固定的 `Accept-Language: en`，不带 cookie，也不使用缓存。不会发送任何关于你或你的用量的信息，也没有遥测。有新版本时，弹出面板会显示一行，带有 **更新**、**发布页面** 和 **跳过此版本**，同一个版本只通知你一次。在你点击 **更新** 之前不会下载任何东西；点击后，应用从 `github.com/s3onghyun/token-yugong/releases/download/v<version>/` 获取该版本的 ZIP，解压到临时文件夹，确认它是同一 bundle ID 的 Token Yugong、正好是该版本、带有与当前应用同一 Developer ID 团队的有效签名（`codesign --verify`）并已公证（`spctl --assess`）（自己构建的 ad-hoc 签名应用只检查签名），然后替换当前运行位置的应用并重新打开。任何一步失败，当前应用都保持不变。如果是用 Homebrew 安装的，则改为显示 `brew upgrade --cask s3onghyun/tap/token-yugong` 和复制按钮，让 Homebrew 的记录保持一致；如果应用所在位置无法替换（没有写入权限的文件夹），请从发布页面下载，再按[安装](#安装)一节替换应用。设置 › *检查更新（每天一次）* 可以关闭此功能；*立即检查* 会马上查询。

## 隐私

Token Yugong 读取你 Mac 上的文件，所有数据都留在本机。无需账号，没有统计分析，没有遥测。

| 读取的内容 | 用途 |
|---|---|
| 每个配置文件运行的 `claude -p /usage`（见上文） | Claude 的官方额度：5 小时和每周的已用百分比、重置时间 |
| 每个配置文件的 `.claude.json`（只读 `oauthAccount.emailAddress`） | 该配置文件那一行的名字 |
| Claude Code 会话日志（`~/.claude/projects`） | 用于爷爷挖土速度和大山的 token 数 |
| `~/.codex/sessions` | Codex 自己的额度和 token 数 |
| `~/.gemini/tmp` | Gemini CLI 的 token 数 |

- **网络：** 愚公自己从不连接 Anthropic；为 `/usage` 运行的 `claude` 会像平时的 Claude Code 一样联网（若有最近的数据，也可能不问就直接回答）。除此之外只有每天一次的更新检查（向 GitHub releases API 发一个 GET，可关闭）、点击 **更新** 时下载的发布 ZIP，以及仅在你粘贴了密钥时，每 15 分钟查询一次 OpenAI 的费用 API 或 DeepSeek 的余额 API。
- **密钥**只存在你的登录钥匙串里，别处没有。
- **设置和历史**（大山、称号）保存在本机的 `TokenPet` UserDefaults 域中；`defaults delete TokenPet` 会清除它们。每次 `/usage` 回答（配置文件、百分比、重置时间；不含邮箱）都记录在 `~/Library/Application Support/TokenPet/claude-readings.log`（最多两个 512 KB 文件），便于追查奇怪的数字；可随时删除。
- 只有在你点 **连接**（先展示改动）或运行 `TokenPet setup` 时，应用才会修改 `~/.claude/settings.json`，而且只改 `statusLine` 并留有备份；`TokenPet setup --undo` 可撤销。

## 数字如何变成宠物

所有规则都写在一页 [LOGIC.md](LOGIC.md) 里，每条规则都有单元测试（`./test.sh`）。简而言之：只用官方额度；何时开始新的窗口由重置时间决定；仅每周额度账号的份额计算不需要保存状态，所以重启或换几台 Mac 得到的结果都一样。

## 开发

`swift run -c release TokenPet` 可用的参数：`--demo lively|steady|straining|resting|morning|cutscene|cycle`、
`--lifetime <tokens>`、`--award rank:<0-9>|feat:<name>`、`--titles`（打开称号窗口）、`--window`（打开愚公窗口）、
`--tempo idle|low|high|veryHigh`、`--visitor wifeDoubting|wifeCheering|zhisou`、`--weekly-only`、`--lang en|ko|ja|zh|pseudo`
（`pseudo`：每条字符串加长约 40% 并带上变音符号，配合 `--render` 查找文字被截断的地方）、
`--stage`（把菜单栏图标和弹出面板放进同一个窗口，便于录屏）、`--allow-capture`、`--open`、
`--settings`、`--guide`、`--pretend-hidden`（试用小窗口回退）、
`--render <dir>`（PNG 静帧）、`--icon-set <dir>`、`--scan-report`（打印读到的内容）、`status`、`setup`（见上文命令行）、
`--anim-stats`。加上 `HOME=<dir>` 可以在一个用完即弃的主目录里运行全部功能。`TOKENPET_PREFS=<domain>` 可以让测试运行不碰你的设置。

角色设定图：`swift run -c release YugongSheet <dir> [--scenes] [--family] [--visitors] [--rewards]`。
`--social` 绘制 `docs/social-preview.png`；`--hero` 绘制 `docs/hero.gif` 的各帧，然后执行：
`ffmpeg -framerate 10 -i <dir>/hero-%03d.png -vf "split[a][b];[a]palettegen=max_colors=128:stats_mode=full[p];[b][p]paletteuse=dither=none" -loop 0 docs/hero.gif`。

参与贡献：从 [good first issue](https://github.com/s3onghyun/token-yugong/issues?q=is%3Aopen+label%3A%22good+first+issue%22) 中挑一个，留言认领，维护者会把它分配给你。
测试：`./test.sh`（macOS）、`cargo test --manifest-path desktop/core/Cargo.toml`（桌面测试版）。
没有 Mac 也可以在任何系统上做翻译、文档和桌面测试版；CI 会在每个拉取请求（包括来自 fork 的）上运行 macOS 测试
（首次贡献者的运行需等维护者批准后开始）。详见 [CONTRIBUTING.md](CONTRIBUTING.md)。

从菜单发送反馈：点击弹出窗口中的对话气泡按钮（或右键点击小窗口）›「**发送反馈…**」，会在浏览器中打开预填好的 GitHub Issue，或打开发往 s3onghyun.hong@gmail.com 的预填邮件；应用本身不会发送任何内容。

## 许可证

- 应用代码（`Package.swift`、`Sources/`、`bridge/`、`scripts/`、`Tests/`）：MIT，见 [LICENSE](LICENSE)。
- 愚公爷爷以及 `assets/` 下的全部内容（以及由其生成的图片，例如 `docs/` 中的图片）**不**适用 MIT 许可证：保留所有权利，仅授予个人使用许可，见 [assets/LICENSE.md](assets/LICENSE.md) 和 [assets/PROVENANCE.md](assets/PROVENANCE.md)。

[更新日志](CHANGELOG.md)
