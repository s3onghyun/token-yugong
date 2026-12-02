import SwiftUI

// Design-only fixture, deliberately separate from the eventual quota-axi adapter.
struct MockProviders: Decodable {
    struct Provider: Decodable, Identifiable {
        struct Window: Decodable, Identifiable {
            let label, kind: String
            let percentRemaining: Double
            let resetsAt, pace: String
            var id: String { kind }
        }
        let provider: String
        let plan: String?
        let windows: [Window]
        let authHint: String?
        var id: String { provider }
    }
    let providers: [Provider]
}

struct ProviderMockRows: View {
    let providers: [MockProviders.Provider]
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("YOUR PROVIDERS").font(.system(size: 10, weight: .bold)).tracking(0.7).foregroundColor(.secondary)
                Spacer()
                Text("% LEFT").font(.system(size: 10, weight: .bold)).tracking(0.7).foregroundColor(.secondary)
            }.padding(.bottom, 8)
            ForEach(providers) { provider in
                Divider()
                HStack(alignment: .top, spacing: 9) {
                    Text(String(provider.provider.prefix(1)).uppercased())
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(provider.authHint == nil ? .white : .secondary)
                        .frame(width: 24, height: 24)
                        .background(Circle().fill(iconColor(provider.provider)))
                    VStack(alignment: .leading, spacing: 7) {
                        HStack {
                            Text(provider.provider.capitalized).font(.system(size: 13, weight: .bold))
                            if let plan = provider.plan { Text(plan).font(.system(size: 10, weight: .semibold)).foregroundColor(.secondary) }
                            Spacer()
                            if provider.authHint == nil {
                                let ahead = provider.windows.contains { $0.pace == "ahead" }
                                Text(ahead ? "Ahead of pace" : "On track")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(ahead ? .orange : .secondary)
                            }
                        }
                        if let hint = provider.authHint {
                            Text(hint).font(.system(size: 11)).foregroundColor(.secondary)
                        } else {
                            ForEach(provider.windows) { window in
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack {
                                        Text(window.label).foregroundColor(.secondary)
                                        Text("· resets \(window.resetsAt)").foregroundColor(.secondary)
                                        Spacer()
                                        Text("\(Int(window.percentRemaining))%").fontWeight(.semibold)
                                    }.font(.system(size: 10))
                                    GeometryReader { geometry in
                                        ZStack(alignment: .leading) {
                                            Capsule().fill(Color.primary.opacity(0.08))
                                            Capsule().fill(window.percentRemaining < 20 ? Color.orange : Color(red: 0.40, green: 0.60, blue: 0.45))
                                                .frame(width: geometry.size.width * window.percentRemaining / 100)
                                        }
                                    }.frame(height: 4)
                                }
                            }
                        }
                    }
                }.padding(.vertical, 10)
            }
        }
    }
    private func iconColor(_ name: String) -> Color {
        switch name {
        case "claude": return Color(red: 0.77, green: 0.48, blue: 0.35)
        case "codex": return Color(red: 0.28, green: 0.47, blue: 0.40)
        default: return Color.secondary.opacity(0.15)
        }
    }
}
