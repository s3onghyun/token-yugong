import SwiftUI

struct ProviderRows: View {
    let providers: [QuotaReport.Provider]
    let now: Date
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                Text(L.t("PROVIDER", "제공자", "プロバイダ", "服务商")).frame(width: 124, alignment: .leading)
                Text(L.t("SESSION", "세션", "セッション", "会话")).frame(width: 105, alignment: .leading)
                Text(L.t("WEEKLY", "주간", "週間", "每周")).frame(width: 105, alignment: .leading)
                Spacer(minLength: 0)
            }.font(.system(size: 9, weight: .bold)).foregroundColor(.secondary).padding(.horizontal, 12).padding(.bottom, 8)
            ForEach(providers) { provider in
                Divider().padding(.horizontal, 12)
                HStack(spacing: 0) {
                    HStack(spacing: 7) {
                        Circle().fill(paceColor(provider)).frame(width: 6, height: 6)
                        HStack(spacing: 4) {
                            Text(provider.provider.capitalized).font(.system(size: 12, weight: .semibold)).lineLimit(1)
                            if let plan = provider.plan { Text(plan).font(.system(size: 10)).foregroundColor(.secondary).lineLimit(1) }
                        }
                    }.frame(width: 124, alignment: .leading)
                    if !provider.usable {
                        Text(provider.hint).font(.system(size: 10)).foregroundColor(.secondary).lineLimit(2)
                    } else {
                        windowCell(provider.currentWindows(at: now).filter { $0.kind == "session" }.min { ($0.percentRemaining ?? 101) < ($1.percentRemaining ?? 101) }).frame(width: 105, alignment: .leading)
                        windowCell(provider.currentWindows(at: now).filter { $0.kind == "weekly" }.min { ($0.percentRemaining ?? 101) < ($1.percentRemaining ?? 101) }).frame(width: 105, alignment: .leading)
                    }
                    Spacer(minLength: 0)
                }.padding(.horizontal, 12).frame(minHeight: 48)
                let extra = provider.currentWindows(at: now).filter { $0.kind != "session" && $0.kind != "weekly" }
                if !extra.isEmpty {
                    ForEach(extra) { window in
                        HStack { Text(window.label); Spacer(); Text("\(QuotaReport.displayedPercent(window.percentRemaining ?? 0))%") }
                            .font(.system(size: 10)).foregroundColor(.secondary).padding(.horizontal, 20).padding(.bottom, 6)
                    }
                }
            }
            HStack(spacing: 5) {
                Circle().fill(Color.green.opacity(0.75)).frame(width: 5, height: 5)
                Text(L.t("On track", "순조로움", "順調", "正常"))
                Circle().fill(Color.orange).frame(width: 5, height: 5).padding(.leading, 6)
                Text(L.t("Ahead of pace", "사용 속도 빠름", "ペース超過", "使用偏快"))
                Spacer()
            }.font(.system(size: 9)).foregroundColor(.secondary).padding(.horizontal, 12).padding(.top, 10)
        }
    }
    private func paceColor(_ provider: QuotaReport.Provider) -> Color {
        guard provider.usable else { return .gray.opacity(0.4) }
        let statuses = provider.currentWindows(at: now).compactMap { $0.pace?.status }
        return statuses.contains("ahead") ? .orange : statuses.contains(where: { $0 == "on_pace" || $0 == "behind" }) ? .green.opacity(0.75) : .gray.opacity(0.4)
    }
    @ViewBuilder private func windowCell(_ window: QuotaReport.Window?) -> some View {
        if let window, let percent = window.percentRemaining {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 4) {
                    GeometryReader { g in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.primary.opacity(0.10))
                            Capsule().fill(percent < 20 ? Color.orange : Color(red: 0.37, green: 0.61, blue: 0.48)).frame(width: g.size.width * percent / 100)
                        }
                    }.frame(width: 44, height: 4)
                    Text("\(QuotaReport.displayedPercent(percent))%").font(.system(size: 11, weight: .semibold, design: .rounded)).monospacedDigit()
                }
                Text(window.reset.map { Fmt.until($0, now: now) } ?? L.t("Reset unknown", "초기화 시각 모름", "リセット不明", "重置时间未知"))
                    .font(.system(size: 9)).foregroundColor(.secondary)
            }
        } else { Text("—").foregroundColor(.secondary) }
    }
}
