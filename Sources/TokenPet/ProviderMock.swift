import SwiftUI
import TokenPetAssets

// Design-only fixture; the quota-axi adapter will use the real schema after review.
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
    let direction: String
    var isB: Bool { direction == "b" }
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                Text("PROVIDER").frame(width: 124, alignment: .leading)
                Text("SESSION").frame(width: 105, alignment: .leading)
                Text("WEEKLY").frame(width: 105, alignment: .leading)
                Spacer()
            }
            .font(.system(size: 9, weight: .bold)).tracking(0.8).foregroundColor(.secondary)
            .padding(.horizontal, 12).padding(.bottom, 8)
            ForEach(providers) { provider in
                if !isB { Divider().padding(.horizontal, 12) }
                HStack(spacing: 0) {
                    HStack(spacing: 7) {
                        Circle().fill(provider.authHint != nil ? Color.gray.opacity(0.35) : provider.windows.contains(where: { $0.pace == "ahead" }) ? Color.orange : Color.green.opacity(0.75)).frame(width: 6, height: 6)
                        HStack(spacing: 4) {
                            Text(provider.provider.capitalized).font(.system(size: 12, weight: .semibold))
                            if let plan = provider.plan { Text(plan).font(.system(size: 10)).foregroundColor(.secondary) }
                        }
                    }.frame(width: 124, alignment: .leading)
                    if let hint = provider.authHint {
                        Text(hint).font(.system(size: 10)).foregroundColor(.secondary)
                    } else {
                        ForEach(provider.windows) { window in
                            windowCell(window).frame(width: 105, alignment: .leading)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12).frame(height: 48)
                .background(isB ? RoundedRectangle(cornerRadius: 9).fill(Color.primary.opacity(0.045)) : nil)
                .padding(.bottom, isB ? 4 : 0)
            }
            HStack(spacing: 5) {
                Circle().fill(Color.green.opacity(0.75)).frame(width: 5, height: 5)
                Text("On track")
                Circle().fill(Color.orange).frame(width: 5, height: 5).padding(.leading, 6)
                Text("Ahead of pace")
                Spacer()
                Text("Reset times shown below bars")
            }.font(.system(size: 9)).foregroundColor(.secondary).padding(.horizontal, 12).padding(.top, 10)
        }
    }
    private func windowCell(_ window: MockProviders.Provider.Window) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 4) {
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.primary.opacity(0.10))
                        Capsule().fill(window.percentRemaining < 20 ? Color.orange : Color(red: 0.37, green: 0.61, blue: 0.48))
                            .frame(width: g.size.width * window.percentRemaining / 100)
                    }
                }.frame(width: 44, height: 4)
                Text("\(Int(window.percentRemaining))%").font(.system(size: 11, weight: .semibold, design: .rounded)).monospacedDigit()
            }
            Text("in \(window.resetsAt)").font(.system(size: 9)).foregroundColor(.secondary)
        }
    }
}
