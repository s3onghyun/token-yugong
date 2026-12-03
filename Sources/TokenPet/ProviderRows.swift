import SwiftUI

func glanceWord(_ glance: Glance) -> String {
    switch glance {
    case .lasts: return L.t("Lasts", "여유", "余裕", "充裕")
    case .tight: return L.t("Tight", "빠듯", "切迫", "紧张")
    case .short: return L.t("Short", "부족", "不足", "不足")
    case .unknown: return L.t("Unknown", "모름", "不明", "未知")
    }
}

func glanceInk(_ glance: Glance, dark: Bool) -> Color {
    switch glance {
    case .lasts: return dark ? Color(red: 0.49, green: 0.82, blue: 0.60) : Color(red: 0.12, green: 0.50, blue: 0.30)
    case .tight: return dark ? Color(red: 0.98, green: 0.74, blue: 0.32) : Color(red: 0.70, green: 0.42, blue: 0.02)
    case .short: return dark ? Color(red: 1.0, green: 0.45, blue: 0.42) : Color(red: 0.76, green: 0.16, blue: 0.14)
    case .unknown: return dark ? Color(white: 0.68) : Color(white: 0.42)
    }
}

func glanceSentence(_ row: GlanceRow, now: Date) -> String {
    let name = row.provider.capitalized
    let pct = row.percent.map { "\(QuotaReport.displayedPercent($0))%" } ?? "—"
    let when = row.reset.map { Fmt.clock($0, now: now) + " " + L.t("reset", "리셋", "リセット", "重置") }
        ?? L.t("reset unknown", "초기화 시각 모름", "リセット不明", "重置时间未知")
    return "\(name) · \(row.label) · \(pct) · \(when)"
}

func glanceVoice(_ row: GlanceRow, now: Date) -> String {
    let name = row.provider.capitalized
    let word = glanceWord(row.glance)
    if let unavailable = row.unavailable {
        return L.t("\(name), \(unavailable), state \(word)", "\(name), \(unavailable), 상태 \(word)",
                   "\(name)、\(unavailable)、状態 \(word)", "\(name)，\(unavailable)，状态 \(word)")
    }
    let pct = row.percent.map { "\(QuotaReport.displayedPercent($0))" } ?? L.t("unknown", "모름", "不明", "未知")
    let when = row.reset.map { Fmt.clock($0, now: now) } ?? L.t("reset unknown", "초기화 시각 모름", "リセット不明", "重置时间未知")
    return L.t("\(name) \(row.label), \(pct) percent remaining, \(word), resets \(when)",
               "\(name) \(row.label), \(pct)퍼센트 남음, \(word), \(when) 리셋",
               "\(name) \(row.label)、残り\(pct)パーセント、\(word)、\(when)にリセット",
               "\(name) \(row.label)，剩余\(pct)%，\(word)，\(when)重置")
}

struct ProviderRows: View {
    let rows: [GlanceRow]
    let now: Date
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(rows) { row in
                Divider().padding(.horizontal, 12)
                rowView(row)
            }
        }
    }

    private func rowView(_ row: GlanceRow) -> some View {
        let ink = glanceInk(row.glance, dark: colorScheme == .dark)
        return HStack(alignment: .center, spacing: 8) {
            Image(systemName: row.glance.symbolName).font(.system(size: 12, weight: .semibold)).foregroundStyle(ink).frame(width: 14)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(glanceWord(row.glance)).font(.system(size: 10, weight: .bold)).foregroundStyle(ink)
                        .frame(width: 52, alignment: .leading).lineLimit(1).minimumScaleFactor(0.8)
                    if let unavailable = row.unavailable {
                        Text(row.provider.capitalized).font(.system(size: 12, weight: .semibold)).lineLimit(1)
                        Text(unavailable).font(.system(size: 10)).foregroundStyle(.secondary).lineLimit(1)
                        Spacer(minLength: 0)
                    } else {
                        Text("\(row.provider.capitalized) · \(row.label)").font(.system(size: 12, weight: .semibold)).lineLimit(1)
                        Spacer(minLength: 4)
                        Text(row.percent.map { "\(QuotaReport.displayedPercent($0))%" } ?? "—")
                            .font(.system(size: 12, weight: .semibold, design: .rounded)).monospacedDigit()
                        Text(row.reset.map { Fmt.clock($0, now: now) } ?? "—")
                            .font(.system(size: 10)).foregroundStyle(.secondary).lineLimit(1)
                            .frame(width: 68, alignment: .trailing)
                    }
                }
                if row.unavailable == nil { meter(row, ink: ink) }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(glanceVoice(row, now: now))
    }

    private func meter(_ row: GlanceRow, ink: Color) -> some View {
        GeometryReader { g in
            let fraction = min(1, max(0, (row.percent ?? 0) / 100))
            ZStack(alignment: .leading) {
                Capsule().fill(Color.primary.opacity(0.12))
                Capsule().fill(ink).frame(width: g.size.width * fraction)
            }
        }
        .frame(height: 4)
        .accessibilityHidden(true)
    }
}
