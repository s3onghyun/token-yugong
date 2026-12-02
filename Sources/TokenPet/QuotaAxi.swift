import Foundation

struct QuotaReport: Decodable {
    struct Window: Decodable, Identifiable {
        struct Pace: Decodable { let status: String }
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
