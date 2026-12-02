import SwiftUI
import TokenPetAssets

enum Fmt {
    static func clock(_ d: Date, now: Date = Date(), tz: TimeZone = .current, lang: Lang = L.lang) -> String {
        var cal = Calendar(identifier: .gregorian); cal.timeZone = tz
        let f = DateFormatter()
        f.locale = lang.locale; f.timeZone = tz
        f.dateFormat = cal.isDate(d, inSameDayAs: now) ? "HH:mm" : (lang == .en ? "EEE HH:mm" : "E HH:mm")
        return f.string(from: d)
    }
    static func until(_ d: Date, now: Date = Date()) -> String {
        let m = max(0, Limits.whole(d.timeIntervalSince(now) / 60))
        if m >= 24 * 60 { return L.t("in \(m / 1440)d \((m % 1440) / 60)h",
                                     "\(m / 1440)일 \((m % 1440) / 60)시간 뒤",
                                     "\(m / 1440)日\((m % 1440) / 60)時間後",
                                     "\(m / 1440)天\((m % 1440) / 60)小时后") }
        if m >= 60 { return L.t("in \(m / 60)h \(m % 60)m",
                                "\(m / 60)시간 \(m % 60)분 뒤",
                                "\(m / 60)時間\(m % 60)分後",
                                "\(m / 60)小时\(m % 60)分钟后") }
        return L.t("in \(m)m", "\(m)분 뒤", "\(m)分後", "\(m)分钟后")
    }
    /// "3m ago", "2h 5m ago": how old a reading is.
    static func ago(_ d: Date, now: Date = Date()) -> String {
        let m = max(0, Limits.whole(now.timeIntervalSince(d) / 60))
        if m >= 60 { return L.t("\(m / 60)h \(m % 60)m ago", "\(m / 60)시간 \(m % 60)분 전", "\(m / 60)時間\(m % 60)分前", "\(m / 60)小时\(m % 60)分钟前") }
        return L.t("\(m)m ago", "\(m)분 전", "\(m)分前", "\(m)分钟前")
    }
    /// A percent used: 100% only when the window is really full, so 99.5 reads 99% and never "100% but still digging".
    static func pct(_ p: Double) -> String { p >= 100 ? "100%" : "\(min(99, Int(p.rounded())))%" }
    /// Compact time left for the menu bar: "5d 2h", "3h 12m", "12m".
    static func left(_ d: Date, now: Date = Date()) -> String {
        let m = max(0, Limits.whole(d.timeIntervalSince(now) / 60))
        if m >= 24 * 60 { return "\(m / 1440)d \((m % 1440) / 60)h" }
        if m >= 60 { return "\(m / 60)h \(m % 60)m" }
        return "\(m)m"
    }
    static func tokens(_ n: Int, lang: Lang = L.lang) -> String {
        if lang != .en {   // East Asian units: 만/억, 万/億, 万/亿
            let (man, oku) = [Lang.ko: ("만", "억"), .ja: ("万", "億"), .zh: ("万", "亿")][lang]!
            if n >= 100_000_000 { return String(format: "%.1f", Double(n) / 1e8) + oku }
            if n >= 10_000 { return "\(n / 10_000)" + man }
            return "\(n)"
        }
        return n >= 1_000_000 ? String(format: "%.1fM", Double(n) / 1e6) : n >= 1000 ? "\(n / 1000)k" : "\(n)"
    }
}

struct PopoverView: View {
    @ObservedObject var model: UsageModel
    var fixedT: TimeInterval? = nil  // set when rendering stills
    var now: Date? = nil
    var cutsceneT: Double? = nil     // stills: freeze the cutscene at this progress
    var inWindow = false             // shown in the Yugong window (SceneWindow), not the popover

    static let sceneSize = CGSize(width: 292, height: 176)
    @State var showSettings = args.contains("--settings")   // demo: open with settings shown
    /// Off: the compact popover (scene, meters, pace, actions). On: title, sources, account, speed, capture. Remembered.
    @AppStorage("popover.more", store: Prefs.store) var showMore = args.contains("--more")
    @State private var mockSceneExpanded = false
    @State private var brewCommandCopied = false
    @State private var clearBrewCopyFeedback: DispatchWorkItem?
    @State private var editingNickname: String?

    /// The Yugong window's ⋯ › Compact: only the scene and its headline. Remembered.
    @AppStorage("sceneWindow.compact", store: Prefs.store) var compactWindow = false

    var body: some View {
        if inWindow && compactWindow {
            VStack(alignment: .leading, spacing: 10) { scene(model.snap); headline(model.snap) }
                .padding(14)
                .frame(width: 320)
        } else if inWindow {
            full
        } else {
            // taller than the screen (settings and more open, under the mini window): scroll instead of being cut
            let measured = full.background(GeometryReader { g in Color.clear.preference(key: FullHeight.self, value: g.size.height) })
            Group {
                if let h = fullHeight, h > model.popoverMaxHeight {
                    ScrollView(.vertical) { measured }.frame(height: model.popoverMaxHeight)
                } else {
                    measured
                }
            }
            .onPreferenceChange(FullHeight.self) { fullHeight = $0 }
        }
    }
    @State private var fullHeight: CGFloat?
    private struct FullHeight: PreferenceKey {
        static var defaultValue: CGFloat = 0
        static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
    }

    private func headline(_ s: Snapshot) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(model.cutsceneDue ? L.t("The mountain is moving!", "산이 옮겨져요!", "山が動いていく！", "山在移动！")
                 : model.finaleDue ? L.t("The mountains are moving!", "두 산이 옮겨져요!", "二つの山が動いていく！", "两座山在移动！") : stateTitle(s.state))
                .font(.system(.headline, design: .rounded))
            Spacer()
            if let d = BarText.detail(s, now: clockNow) {
                Text(d).font(.subheadline.monospacedDigit().weight(.semibold)).foregroundColor(.secondary)
            }
        }
    }

    @ViewBuilder private var full: some View {
        providerPopover
    }

    private var providerPopover: some View {
        let fixture = arg("--provider-mock").flatMap { try? Data(contentsOf: URL(fileURLWithPath: $0)) }.flatMap { try? QuotaReport.parse($0) }
        let report = fixture ?? model.quota
        let now = fixture == nil ? Date() : (report.flatMap { QuotaReport.date($0.generatedAt) } ?? Date())
        let tightest = report?.tightest(at: now)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Image(nsImage: TokenPetAssets.appIcon(size: 40)).interpolation(.none).frame(width: 40, height: 40)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Token Yugong").font(.system(size: 15, weight: .bold, design: .rounded))
                    Text(L.t("Your limits at a glance", "한눈에 보는 사용 한도", "リミットをひと目で", "一目了然的额度"))
                        .font(.system(size: 11)).foregroundColor(.secondary)
                }
                Spacer()
                if let (provider, window) = tightest, let percent = window.percentRemaining {
                    ZStack {
                        Circle().stroke(Color.primary.opacity(0.10), lineWidth: 4)
                        Circle().trim(from: 0, to: percent / 100).stroke(percent < 20 ? Color.orange : Color.green, style: StrokeStyle(lineWidth: 4, lineCap: .round)).rotationEffect(.degrees(-90))
                        Text("\(QuotaReport.displayedPercent(percent))%").font(.system(size: 10, weight: .bold, design: .rounded)).monospacedDigit()
                    }.frame(width: 38, height: 38)
                    VStack(alignment: .trailing, spacing: 3) {
                        Text(L.t("Lowest left", "가장 적게 남음", "残り最小", "最低剩余")) .font(.system(size: 11, weight: .bold)).foregroundColor(.secondary)
                        Text("\(provider.provider.capitalized) · \(window.label)").font(.system(size: 10)).foregroundColor(.secondary).lineLimit(1)
                    }
                }
            }.padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 14)
            if let report, !report.visible.isEmpty {
                ProviderRows(providers: report.visible, now: now).padding(.horizontal, 4)
            } else {
                Text(model.quotaError ?? L.t("No providers found. Set one up with quota-axi.", "제공자가 없어요. quota-axi에서 설정해 주세요.", "プロバイダがありません。quota-axi で設定してください。", "没有服务商。请在 quota-axi 中设置。"))
                    .font(.caption).foregroundColor(.secondary).padding(16)
            }
            if mockSceneExpanded { scene(model.snap).frame(maxWidth: .infinity).padding(.top, 12) }
            if showSettings { settings.padding(.horizontal, 16).padding(.top, 8) }
            HStack {
                Button { mockSceneExpanded.toggle() } label: {
                    Label(mockSceneExpanded ? L.t("Hide Yugong", "우공 접기", "愚公を隠す", "收起愚公") : L.t("Show Yugong", "우공 보기", "愚公を見る", "查看愚公"), systemImage: mockSceneExpanded ? "chevron.up" : "chevron.down")
                }.buttonStyle(.plain)
                Spacer()
                Button { showSettings.toggle() } label: { Image(systemName: "gearshape") }.buttonStyle(.plain)
                Button(L.t("Refresh", "새로고침", "更新", "刷新")) { model.refresh() }.disabled(model.scanning)
                Button(L.t("Window", "창", "ウィンドウ", "窗口")) { model.openWindow?() }
                Button(L.t("Quit", "종료", "終了", "退出")) { NSApp.terminate(nil) }
            }.buttonStyle(.plain).font(.system(size: 10, weight: .medium)).foregroundColor(.secondary).padding(.horizontal, 16).padding(.vertical, 14)
        }.frame(width: 390)
    }

    private var clockNow: Date { now ?? Date() }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 8) {
            Divider()
            Text(L.t("Settings", "설정", "設定", "设置")).font(.caption.weight(.bold)).foregroundColor(.secondary)
            Picker(L.t("Language", "언어", "言語", "语言"), selection: $model.language) {
                Text(L.t("System", "시스템", "システム", "跟随系统")).tag("auto")
                Text("English").tag("en")
                Text("한국어").tag("ko")
                Text("日本語").tag("ja")
                Text("简体中文").tag("zh")
            }
            Picker(L.t("Menu bar number", "메뉴바 숫자", "メニューバーの数字", "菜单栏数字"), selection: $model.barText) {
                Text(L.t("Percent used (24%)", "사용한 % (24%)", "使用率（24%）", "已用百分比（24%）")).tag(BarText.percent)
                Text(L.t("Time to reset (3h 12m)", "리셋까지 (3h 12m)", "リセットまで（3h 12m）", "距重置（3h 12m）")).tag(BarText.timeLeft)
                Text(L.t("Reset time (Mon 04:00)", "리셋 시각 (월 04:00)", "リセット時刻（月 04:00）", "重置时间（周一 04:00）")).tag(BarText.resetClock)
                Text(L.t("None", "없음", "なし", "无")).tag(BarText.none)
            }
            Picker(L.t("Mini window", "작은 창", "ミニウィンドウ", "小窗口"), selection: $model.miniMode) {
                Text(L.t("When the menu bar is full", "메뉴바가 꽉 찼을 때", "メニューバーがいっぱいのとき", "菜单栏满时")).tag(MiniMode.auto)
                Text(L.t("Always", "항상", "常に", "始终")).tag(MiniMode.always)
                Text(L.t("Never", "끔", "表示しない", "从不")).tag(MiniMode.off)
            }
            Toggle(L.t("Notify when the limit is used up and when it resets",
                       "한도가 다 찼을 때와 다시 풀릴 때 알림",
                       "リミットに達したときとリセットされたときに通知",
                       "额度用完和重置时通知"), isOn: $model.notifyLimits)
            let login = model.launchAtLogin
            Toggle(L.t("Open at login",
                       "로그인할 때 열기",
                       "ログイン時に開く",
                       "登录时打开"), isOn: Binding(get: { login == .enabled || login == .requiresApproval },
                                                                       set: { model.setLaunchAtLogin($0) }))
                .disabled(!model.canLaunchAtLogin)
                .help(model.canLaunchAtLogin ? "" : L.t("Only in the app bundle (scripts/bundle.sh)",
                                                        "앱 번들에서만 (scripts/bundle.sh)",
                                                        "アプリバンドルでのみ（scripts/bundle.sh）",
                                                        "仅限应用包（scripts/bundle.sh）"))
            Toggle(L.t("Hide background props", "배경 소품 숨기기", "背景の小物を隠す", "隐藏背景小物件"), isOn: $model.hideProps)
                .help(L.t("The title rewards in the sky, on the horizon and on the ground. Grandpa's own gear stays.",
                          "칭호로 생긴 하늘·지평선·땅의 소품을 감춰요. 할아버지의 연장은 그대로예요.",
                          "称号でもらった空・地平線・地面の小物を隠します。おじいさんの道具はそのままです。",
                          "隐藏称号带来的天空、地平线和地面上的小物件。爷爷自己的工具不变。"))
            Toggle(L.t("Open the Yugong window when the app starts",
                       "앱이 열릴 때 우공 창도 열기",
                       "アプリ起動時に愚公ウィンドウも開く",
                       "应用启动时同时打开愚公窗口"), isOn: $model.windowAtLaunch)
            if login == .requiresApproval {
                Text(L.t("Allow it in System Settings › General › Login Items.",
                         "시스템 설정 › 일반 › 로그인 항목에서 허용해 주세요.",
                         "システム設定 › 一般 › ログイン項目で許可してください。",
                         "请在 系统设置 › 通用 › 登录项 中允许。"))
                    .font(.caption).foregroundColor(.secondary)
            }
            HStack {
                Toggle(L.t("Check for updates (once a day)", "새 버전 확인 (하루 한 번)", "アップデートを確認（1日1回）", "检查更新（每天一次）"),
                       isOn: $model.checkUpdates)
                Spacer()
                Button(L.t("Check now", "지금 확인", "今すぐ確認", "立即检查")) { model.checkForUpdate(asked: true) }
                    .disabled(!model.checkUpdates || model.appVersion == nil || model.updateStatus == .checking)
            }
            if let line = updateStatusLine { Text(line).font(.caption).foregroundColor(.secondary) }

        }
        .font(.callout)
    }

    private var updateStatusLine: String? {
        guard let current = model.appVersion else {
            return L.t("Update checks need the app bundle (scripts/bundle.sh)", "새 버전 확인은 앱 번들에서만 (scripts/bundle.sh)",
                       "アップデート確認はアプリバンドルでのみ（scripts/bundle.sh）", "检查更新仅限应用包（scripts/bundle.sh）")
        }
        switch model.updateStatus {
        case .checking: return L.t("Token Yugong \(current) · checking…", "Token Yugong \(current) · 확인하는 중…", "Token Yugong \(current)・確認中…", "Token Yugong \(current) · 正在检查…")
        case .failed: return L.t("Token Yugong \(current) · couldn't reach GitHub", "Token Yugong \(current) · GitHub에 연결하지 못했어요",
                                 "Token Yugong \(current)・GitHub に接続できませんでした", "Token Yugong \(current) · 无法连接 GitHub")
        case .upToDate where !(model.latestVersion.flatMap(SemVer.init).map { current < $0 } ?? false):   // not when a newer one was skipped
            return L.t("Token Yugong \(current) · up to date", "Token Yugong \(current) · 최신 버전이에요", "Token Yugong \(current)・最新です", "Token Yugong \(current) · 已是最新版本")
        default: return "Token Yugong \(current)"
        }
    }

    private func info(_ s: Snapshot, t: Double) -> SceneInfo {
        func fill(_ r: Role) -> Double? { model.family.roles[r] == nil ? nil : s.members[r]?.fill ?? 0 }   // assigned but unknown: an empty meter
        var i = SceneInfo(state: s.state, carrier: s.carrier, mountainLeft: model.mountainLeft, grandson: fill(.grandson),
                          night: s.state == .resting || model.night,
                          cutscene: playing ? (cutsceneT ?? model.cutsceneStart.map { min(1, Date().timeIntervalSince($0) / 4.5) }
                                                         ?? (t / 7).truncatingRemainder(dividingBy: 1)) : nil)
        i.tempo = model.tempo
        i.son = fill(.son); i.boy = fill(.boy)
        i.visitor = model.visitor
        i.titles = model.rewards
        i.props = !model.hideProps
        i.finale = !model.cutsceneDue && model.finaleDue
        i.longRest = s.resting && (s.week?.pct ?? 0) >= 100
        if !playing, case .rank(let r)? = model.awards.first { i.sparkle = r + 1 }   // the new reward glints while the magpie tells
        return i
    }

    /// A cutscene is on: a mountain milestone or the #10 finale.
    private var playing: Bool { model.cutsceneDue || model.finaleDue }

    @ViewBuilder private func scene(_ s: Snapshot) -> some View {
        let night = !playing && (s.state == .resting || model.night)   // the cutscene sky is always golden
        let award = playing ? nil : model.awards.first   // the cutscene comes first
        let visit = award == nil ? model.visitor.map(Visitors.lines) : nil
        ZStack(alignment: .topTrailing) {
            Group {
                if let t = fixedT {
                    sceneImage(s, t: t)
                } else {
                    TimelineView(.animation(minimumInterval: 1.0 / 8)) { ctx in
                        sceneImage(s, t: model.phase(at: ctx.date.timeIntervalSinceReferenceDate))
                    }
                }
            }
            if let award { celebration(award, night: night) }
            if let visit {
                // the visitor's bubble over her (his) head at the left; Grandpa answers in his
                bubble(visit.0, size: 11, night: night)
                    .frame(maxWidth: 108, alignment: .leading)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            if award == nil {   // during a celebration the magpie has the floor
                bubble(model.cutsceneDue ? cutsceneLine : model.finaleDue ? finaleLine : visit?.1 ?? speech(s), size: playing || visit != nil ? 12 : 13, night: night)
                    .frame(maxWidth: playing ? 250 : visit != nil ? 158 : 150, alignment: .trailing)   // the cutscene line stays above his head
                    .padding(10)
            }
            if playing {
                Button { model.cutsceneDue ? model.finishCutscene() : model.finishFinale() } label: {
                    Text(model.cutsceneDue ? L.t("On to the next mountain", "다음 산으로", "次の山へ", "去下一座山")
                                           : L.t("Walk the open road", "탁 트인 길로", "開けた道へ", "走上大路"))
                        .font(.caption.weight(.bold)).foregroundColor(.white)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(Capsule().fill(Color(red: 0.75, green: 0.28, blue: 0.23)))
                }
                .buttonStyle(.plain)
                .padding(10)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            }
        }
        .frame(width: Self.sceneSize.width, height: Self.sceneSize.height)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    /// A new title: confetti over the scene, the magpie at the top left with the news, and a button to say thanks.
    @ViewBuilder private func celebration(_ a: Award, night: Bool) -> some View {
        Group {
            if let t = fixedT {
                Image(nsImage: TokenPetAssets.confetti(t: t, size: Self.sceneSize)).interpolation(.none)
            } else {
                TimelineView(.animation(minimumInterval: 1.0 / 8, paused: Motion.reduce)) { ctx in
                    Image(nsImage: TokenPetAssets.confetti(t: ctx.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 600),
                                                           size: Self.sceneSize)).interpolation(.none)
                }
            }
        }
        .allowsHitTesting(false)
        HStack(alignment: .top, spacing: 4) {
            Image(nsImage: TokenPetAssets.magpie(size: 28, t: fixedT ?? 0)).interpolation(.none)
            bubble(a.announcement, size: 11, night: night)
        }
        .frame(maxWidth: 230, alignment: .leading)
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        Button { model.dismissAward() } label: {
            Text(L.t("Thanks, magpie", "고마워, 까치야", "ありがとう、カササギ", "谢谢你，喜鹊"))
                .font(.caption.weight(.bold)).foregroundColor(.white)
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(Capsule().fill(TitleCard.gold))
        }
        .buttonStyle(.plain)
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
    }

    private func bubble(_ text: String, size: CGFloat, night: Bool) -> some View {
        Text(text)
            .font(.system(size: size, weight: .semibold, design: .rounded))
            .foregroundColor(night ? .white : Color(red: 0.16, green: 0.13, blue: 0.11))
            .padding(.horizontal, 9).padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(night ? 0.14 : 0.82)))
            .fixedSize(horizontal: false, vertical: true)
    }

    private func sceneImage(_ s: Snapshot, t: Double) -> some View {
        Image(nsImage: Yugong.scene(info(s, t: t), t: t, size: Self.sceneSize))
            .interpolation(.none)
            .frame(width: Self.sceneSize.width, height: Self.sceneSize.height)
    }

    private var mountainRow: some View {
        let m = model.mountain, left = model.mountainLeft
        let carried = model.demoMountainLeft.map { (1 - $0) * m.size } ?? m.tokens
        return VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(L.t("\(m.name): \(Int(((1 - left) * 100).rounded()))% carried away",
                         "\(m.name) \(Int(((1 - left) * 100).rounded()))% 옮김",
                         "\(m.name) \(Int(((1 - left) * 100).rounded()))% 運んだ",
                         "\(m.name) 已搬走 \(Int(((1 - left) * 100).rounded()))%"))
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text(L.t("\(Fmt.tokens(Int(carried))) tokens so far",
                         "지금까지 \(Fmt.tokens(Int(carried))) 토큰",
                         "これまで \(Fmt.tokens(Int(carried))) トークン",
                         "累计 \(Fmt.tokens(Int(carried))) token"))
                    .font(.caption).foregroundColor(.secondary)
            }
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.primary.opacity(0.08))
                    Capsule().fill(Color(red: 0.75, green: 0.28, blue: 0.23)).frame(width: max(4, g.size.width * CGFloat(1 - left)))
                }
            }
            .frame(height: 6)
        }
    }

    private var cutsceneLine: String {
        L.t("Heaven was moved, and sent Kua'e's two sons to carry the mountain away!",
            "하늘이 감동해 과아씨의 두 아들을 보내 산을 업어 가게 했어요!",
            "天が心を打たれ、夸娥氏の二人の息子に山を背負って運ばせました！",
            "天帝被感动，派夸娥氏的两个儿子把山背走了！")
    }

    private var finaleLine: String {
        L.t("Kua'e's two sons carry the mountains away: one to the east, one to the south. The road is open!",
            "과아씨의 두 아들이 산 하나는 동쪽, 하나는 남쪽으로 옮겨요. 이제 길이 막힘없이 뚫렸어요!",
            "夸娥氏の二人の息子が、山を一つは東へ、一つは南へ運びます。道がまっすぐ開けました！",
            "夸娥氏的两个儿子把一座山背到东边，一座背到南边。从此道路畅通！")
    }

    private func stateTitle(_ st: PetState) -> String {
        if !model.snap.known { return L.t("Grandpa doesn't know your limits", "할아버지도 한도를 몰라요", "おじいさんにもリミットがわかりません", "爷爷也不知道你的额度") }
        switch st {
        case .lively:    return L.t("Grandpa is digging happily", "할아버지 신나게 파는 중", "おじいさん、楽しく掘っています", "爷爷正开心地挖着")
        case .steady:    return L.t("Steady digging", "꾸준히 파는 중", "こつこつ掘っています", "稳稳地挖着")
        case .straining: return model.snap.daily != nil ? L.t("Ahead of today's share: take it slow",
                                                              "오늘 몫 넘음 · 천천히",
                                                              "今日の取り分超え・ゆっくりと",
                                                              "超过今日份额 · 慢慢来")
                                                        : L.t("Grandpa is straining", "할아버지 힘에 부쳐요", "おじいさん、息が上がっています", "爷爷有点吃力")
        case .resting:
            guard let w = model.snap.wakeAt else { return L.t("Carrier full: resting", "지게 가득 · 쉬는 중", "背負子いっぱい・休憩中", "背架满了 · 休息中") }
            let u = Fmt.until(w, now: clockNow)
            return L.t("Resting · back \(u)", "쉬는 중 · \(u) 다시 퍼요", "休憩中・\(u)に再開", "休息中 · \(u)接着挖")
        case .morning:   return L.t("Morning! Fresh carrier", "아침이에요 · 지게 비움", "朝です・背負子は空っぽ", "早上好 · 背架清空了")
        }
    }

    private func speech(_ s: Snapshot) -> String {
        if !s.known { return L.t("Don't know how full the carrier is.", "지게가 얼마나 찼는지 모르겠구먼.", "背負子がどれだけ詰まっとるか、わからんのう。", "背架装了多少，我也不知道哇。") }
        switch s.state {
        case .lively:
            return model.night ? L.t("Yawn… still digging this late?", "하암… 밤이 깊었구먼", "ふわぁ…夜も更けたのう", "哈欠…夜深了哟")
                               : L.t("One shovel, one shovel less mountain!",
                                     "한 삽이면 한 삽만큼 줄지, 허허!",
                                     "ひとすくい掘れば、ひとすくい分減るんじゃ、ほっほっ！",
                                     "挖一锹，山就少一锹，呵呵！")
        case .steady:    return L.t("Steady now, steady.", "쉬엄쉬엄, 꾸준히 가세.", "ぼちぼち、こつこつじゃ。", "慢慢来，稳稳地挖。")
        case .straining:
            return s.daily != nil ? L.t("Past today's share. Easy, the week is long.",
                                        "오늘 몫은 넘었구먼. 천천히 하세, 한 주는 길어",
                                        "今日の分は超えたのう。ゆっくりやろう、一週間は長いぞ",
                                        "今天的份额超了。慢点儿，一周还长着呢")
                                  : L.t("Oof, my back… slow down a bit?", "어이구 허리야… 좀 천천히 퍼세", "あいたた、腰が…ちと、ゆっくり掘らんか", "哎哟我的腰…挖慢一点吧")
        case .resting:
            let w = s.wakeAt.map { Fmt.clock($0, now: clockNow) } ?? "?"
            return L.t("Carrier's full.\nBack to digging at \(w)",
                       "지게가 꽉 찼구먼.\n\(w)에 다시 퍼요",
                       "背負子がいっぱいじゃ。\n\(w)にまた掘るぞ",
                       "背架装满啦。\n\(w) 再接着挖")
        case .morning:   return L.t("Morning! Shovel's waiting.", "에헴, 아침이구먼! 다시 퍼 볼까", "おほん、朝じゃ！また掘るとするか", "咳咳，天亮啦！接着挖吧")
        }
    }

    /// `pace`: a pace guide, not a limit, so 100% and over is not drawn as "full, resting".
    @ViewBuilder private func meterRow(_ label: String, _ m: Meter?, pace: Bool = false, missingWindow: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(label).font(.subheadline.weight(.semibold))
                Spacer()
                if let m {
                    Text(pace ? "\(Int(m.pct.rounded()))%" : Fmt.pct(m.pct)).font(.subheadline.monospacedDigit().weight(.semibold))
                } else {
                    Text(missingWindow ? L.t("not reported", "이번 응답에는 없음", "今回の応答にはなし", "本次响应未报告")
                                       : L.t("don't know", "모름", "わからない", "不知道")).font(.caption).foregroundColor(.secondary)
                }
            }
            GeometryReader { g in
                let p = min(1, max(0, (m?.pct ?? 0) / 100))
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.primary.opacity(0.08))
                    Capsule().fill(barColor(pace ? min(m?.pct ?? 0, 99) : m?.pct ?? 0)).frame(width: max(p > 0 ? 8 : 0, g.size.width * p))
                }
            }
            .frame(height: 8)
            Text(missingWindow && m == nil
                 ? L.t("showing the weekly limit below", "아래에 주간 한도를 보여 줘요",
                       "下に週間リミットを表示しています", "下方显示每周额度")
                 : resetText(m)).font(.caption).foregroundColor(.secondary)
        }
    }

    private func barColor(_ p: Double) -> Color {
        p >= 100 ? Color(red: 0.42, green: 0.45, blue: 0.85) : p >= 80 ? Color(red: 0.96, green: 0.45, blue: 0.35) : Color(red: 0.30, green: 0.72, blue: 0.52)
    }

    /// " (resets Mon 04:00)", or nothing while the weekly reset time is unknown.
    private func weeklyReset(_ s: Snapshot) -> String {
        guard let r = s.week?.resetsAt else { return "" }
        return L.t(" (resets \(Fmt.clock(r, now: clockNow)))",
                   "(\(Fmt.clock(r, now: clockNow)) 리셋)",
                   "（\(Fmt.clock(r, now: clockNow))にリセット）",
                   "（\(Fmt.clock(r, now: clockNow)) 重置）")
    }

    private func resetText(_ m: Meter?) -> String {
        guard let m else { return " " }
        if m.resetUnavailable {
            return L.t("reset time was not reported", "리셋 시간은 보고되지 않았어요",
                       "リセット時刻は報告されていません", "未报告重置时间")
        }
        guard let r = m.resetsAt else { return L.t("fresh window — starts with your next message",
                                                   "새 구간 — 다음 메시지부터 시작",
                                                   "新しい区間 — 次のメッセージから開始",
                                                   "新的时段 — 从下一条消息开始") }
        return L.t("resets \(Fmt.clock(r, now: clockNow)) (\(Fmt.until(r, now: clockNow)))",
                   "\(Fmt.clock(r, now: clockNow)) 리셋 (\(Fmt.until(r, now: clockNow)))",
                   "\(Fmt.clock(r, now: clockNow))にリセット（\(Fmt.until(r, now: clockNow))）",
                   "\(Fmt.clock(r, now: clockNow)) 重置（\(Fmt.until(r, now: clockNow))）")
    }

    /// The windows a reading has: 5-hour, weekly, and a billed API's month.
    @ViewBuilder private func windowRows(_ r: Reading) -> some View {
        if r.five == nil && r.week == nil && r.month == nil { meterRow(L.t("Limit", "한도", "リミット", "额度"), nil) }
        if let f = r.five { meterRow(L.t("5-hour", "5시간", "5時間", "5 小时"), f) }
        if let w = r.week { meterRow(L.t("Weekly", "주간", "週間", "每周"), w) }
        if let m = r.month { meterRow(L.t("This month's budget", "이번 달 예산", "今月の予算", "本月预算"), m) }
    }

    @ViewBuilder private func note(_ text: String) -> some View {
        if !text.isEmpty { Text(text).font(.caption).foregroundColor(.secondary).fixedSize(horizontal: false, vertical: true) }
    }

    /// Where an AI's numbers come from, or why there are none. `at` = when the numbers were reported.
}
