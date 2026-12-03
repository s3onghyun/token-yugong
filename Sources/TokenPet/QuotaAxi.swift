import Foundation

struct QuotaReport: Decodable {
    struct Window: Decodable, Identifiable {
        struct Pace: Decodable {
            let status: String
            /// Points of allowance versus the reset clock. Positive lasts; negative runs out early.
            let reservePercentPoints: Double?
        }
        let id: String
        let label: String
        let kind: String
        let percentRemaining: Double?
        let resetsAt: String?
        let pace: Pace?
        let shareOf: String?
        var reset: Date? { resetsAt.flatMap(QuotaReport.date) }
    }
    struct Provider: Decodable, Identifiable {
        struct State: Decodable {
            let status: String
            let stale: Bool?
            let error: String?
            let remedyCommand: String?
            let untrustedWindowIds: [String]?
        }
        let provider: String
        let accountKey: String?
        let plan: String?
        let windows: [Window]
        let state: State
        let notSetUp: Bool?
        var id: String { provider + ":" + (accountKey ?? "default") }
        var usable: Bool { state.status == "fresh" && state.stale != true }
        var trustedWindows: [Window] {
            guard usable else { return [] }
            return windows.filter { w in
                w.shareOf == nil && !(state.untrustedWindowIds ?? []).contains(w.id) &&
                w.percentRemaining.map { $0.isFinite && (0...100).contains($0) } == true
            }
        }
        func currentWindows(at now: Date) -> [Window] {
            trustedWindows.filter { $0.resetsAt == nil || $0.reset.map { $0 > now } == true }
        }
        var hint: String {
            if let remedy = state.remedyCommand { return remedy }
            if state.status == "auth_required" { return "Sign in to \(provider.capitalized)" }
            return state.error ?? "Usage unavailable"
        }
    }
    let schemaVersion: Int
    let generatedAt: String
    let providers: [Provider]
    var visible: [Provider] { providers.filter { $0.notSetUp != true } }
    func tightest(at now: Date) -> (Provider, Window)? {
        visible.flatMap { provider in provider.currentWindows(at: now).map { (provider, $0) } }
            .min { ($0.1.percentRemaining ?? 101) < ($1.1.percentRemaining ?? 101) }
    }
    static func parse(_ data: Data) throws -> QuotaReport {
        let report = try JSONDecoder().decode(QuotaReport.self, from: data)
        guard report.schemaVersion == 5 || report.schemaVersion == 6 else { throw CocoaError(.fileReadCorruptFile) }
        return report
    }
    func snapshot(now: Date, members: [Role: Reading?] = [:]) -> Snapshot {
        guard let (_, window) = tightest(at: now), let remaining = window.percentRemaining else {
            return Logic.evaluate(main: nil, members: members, now: now)
        }
        let reading = Reading(five: Meter(pct: 100 - remaining, resetsAt: window.reset), week: nil, at: now)
        return Logic.evaluate(main: reading, members: members, now: now)
    }
    static func displayedPercent(_ value: Double) -> Int {
        value <= 0 ? 0 : value >= 100 ? 100 : min(99, max(1, Int(value.rounded())))
    }
    static func date(_ text: String) -> Date? {
        let f = ISO8601DateFormatter(); f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = f.date(from: text) { return d }
        f.formatOptions = [.withInternetDateTime]; return f.date(from: text)
    }

    /// One popover row. Windows sort by urgency; a provider with no current window stays last.
    func glanceRows(at now: Date) -> [GlanceRow] {
        var rows: [GlanceRow] = []
        for provider in visible {
            let windows = provider.currentWindows(at: now)
            if windows.isEmpty {
                rows.append(GlanceRow(id: provider.id + ":unavailable", provider: provider.provider, label: "",
                                       percent: nil, reset: nil, glance: .unknown, unavailable: provider.hint))
                continue
            }
            for window in windows {
                rows.append(GlanceRow(id: provider.id + ":" + window.id, provider: provider.provider, label: window.label,
                                       percent: window.percentRemaining, reset: window.reset,
                                       glance: GlanceRule.state(percent: window.percentRemaining, pace: window.pace?.status,
                                                                 reserve: window.pace?.reservePercentPoints),
                                       unavailable: nil))
            }
        }
        return rows.sorted { a, b in
            let ar = a.unavailable == nil ? a.glance.urgency : 4
            let br = b.unavailable == nil ? b.glance.urgency : 4
            if ar != br { return ar < br }
            let ap = a.percent ?? 101, bp = b.percent ?? 101
            if ap != bp { return ap < bp }
            return a.id < b.id
        }
    }
}

/// How urgent one quota window looks. `short` sorts first.
enum Glance: String, Equatable {
    case unknown, lasts, tight, short
    var urgency: Int {
        switch self {
        case .short: return 0
        case .tight: return 1
        case .unknown: return 2
        case .lasts: return 3
        }
    }
    var symbolName: String {
        switch self {
        case .lasts: return "checkmark.circle.fill"
        case .tight: return "exclamationmark.triangle.fill"
        case .short: return "exclamationmark.octagon.fill"
        case .unknown: return "questionmark.circle"
        }
    }
}

struct GlanceRow: Identifiable, Equatable {
    let id: String
    let provider: String
    let label: String
    let percent: Double?
    let reset: Date?
    let glance: Glance
    /// Set when the provider has no current window. The text is quota-axi's own hint.
    let unavailable: String?
}

/// Popover color for one window, from the percent and pace quota-axi already sends.
/// Order: no usable percent, then the 10% floor, then pace.
enum GlanceRule {
    static let floor = 10.0
    /// An `ahead` window with reserve above this is tight (runs out near the reset). At or below it, short.
    static let nearReserve = -15.0
    static func state(percent: Double?, pace: String?, reserve: Double?) -> Glance {
        guard let percent, percent.isFinite, (0...100).contains(percent) else { return .unknown }
        if percent <= floor { return .short }
        switch pace {
        case "behind", "on_pace": return .lasts
        case "ahead":
            if let reserve, reserve.isFinite, reserve > nearReserve { return .tight }
            return .short
        default: return .unknown
        }
    }
}

enum QuotaAxi {
    static func read() throws -> QuotaReport {
        let env = ProcessInfo.processInfo.environment
        let paths = ["/opt/homebrew/bin", "/usr/local/bin"] + (env["PATH"] ?? "").split(separator: ":").map(String.init)
        guard let executable = paths.map({ $0 + "/quota-axi" }).first(where: { FileManager.default.isExecutableFile(atPath: $0) }) else {
            throw NSError(domain: "QuotaAxi", code: 1, userInfo: [NSLocalizedDescriptionKey: "Install quota-axi to show provider limits."])
        }
        let process = Process(), output = Pipe()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = ["--json", "--max-age", "5m"]
        var environment = env
        environment["PATH"] = paths.joined(separator: ":") + ":/usr/bin:/bin"
        process.environment = environment
        process.standardOutput = output; process.standardError = FileHandle.nullDevice; process.standardInput = FileHandle.nullDevice
        try process.run()
        DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 45) { if process.isRunning { process.terminate() } }
        let data = output.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return try QuotaReport.parse(data) // quota-axi can exit nonzero with a valid attention report
    }
}
