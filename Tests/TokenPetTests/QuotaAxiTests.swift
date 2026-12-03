import Foundation
import Testing
@testable import TokenPet

@Suite struct QuotaAxiTests {
    private func fixture() throws -> QuotaReport {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        return try QuotaReport.parse(Data(contentsOf: root.appendingPathComponent("docs/mock/providers.json")))
    }
    @Test func parsesFixtureAndFindsLowestAcrossProviders() throws {
        let report = try fixture()
        #expect(report.visible.map(\.provider) == ["claude", "codex", "grok"])
        #expect(report.visible[0].plan == "Max")
        #expect(report.visible[0].windows[0].pace?.status == "on_pace")
        #expect(report.visible[0].windows[0].reset != nil)
        #expect(report.tightest(at: QuotaReport.date("2026-12-02T12:00:00Z")!)?.0.provider == "codex")
        #expect(report.tightest(at: QuotaReport.date("2026-12-02T12:00:00Z")!)?.1.percentRemaining == 12)
        #expect(report.visible[2].hint == "Sign in to Grok to see usage")
        let now = QuotaReport.date("2026-12-02T12:00:00Z")!
        #expect(report.snapshot(now: now).headline?.pct == 88)
        #expect(report.snapshot(now: now).state == .straining)
        let later = QuotaReport.date("2027-01-01T00:00:00Z")!
        #expect(report.tightest(at: later) == nil)
        #expect(!report.snapshot(now: later).known)
    }
    @Test func staleUntrustedAndShareWindowsNeverBecomeTightest() throws {
        let data = Data(#"{"schemaVersion":6,"generatedAt":"2026-12-02T12:00:00Z","providers":[{"provider":"one","accountKey":"a","state":{"status":"fresh","untrustedWindowIds":["u"]},"windows":[{"id":"u","label":"bad","kind":"session","percentRemaining":1},{"id":"s","label":"share","kind":"model","percentRemaining":2,"shareOf":"w"},{"id":"w","label":"week","kind":"weekly","percentRemaining":35}]},{"provider":"two","state":{"status":"stale","stale":true},"windows":[{"id":"x","label":"week","kind":"weekly","percentRemaining":0}]}]}"#.utf8)
        let report = try QuotaReport.parse(data)
        #expect(report.tightest(at: QuotaReport.date("2026-12-02T12:00:00Z")!)?.1.id == "w")
        #expect(report.visible[0].id == "one:a")
        #expect(report.visible[1].trustedWindows.isEmpty)
    }
    @Test func missingAndInvalidValuesAreNotGuessed() throws {
        let data = Data(#"{"schemaVersion":5,"generatedAt":"2026-12-02T12:00:00Z","providers":[{"provider":"x","state":{"status":"fresh"},"windows":[{"id":"a","label":"session","kind":"session"},{"id":"b","label":"week","kind":"weekly","percentRemaining":120}]}]}"#.utf8)
        #expect(try QuotaReport.parse(data).tightest(at: Date()) == nil)
        #expect(throws: (any Error).self) { try QuotaReport.parse(Data(#"{"schemaVersion":99,"generatedAt":"x","providers":[]}"#.utf8)) }
        #expect(throws: (any Error).self) { try QuotaReport.parse(Data("bad".utf8)) }
        #expect(QuotaReport.displayedPercent(0.1) == 1)
        #expect(QuotaReport.displayedPercent(99.9) == 99)
    }
    @Test func glanceStateFollowsTheFloorThenPace() {
        #expect(GlanceRule.state(percent: 72, pace: "on_pace", reserve: nil) == .lasts)
        #expect(GlanceRule.state(percent: 64, pace: "behind", reserve: 12) == .lasts)
        #expect(GlanceRule.state(percent: 11, pace: "on_pace", reserve: nil) == .lasts)
        #expect(GlanceRule.state(percent: 10, pace: "behind", reserve: 40) == .short)
        #expect(GlanceRule.state(percent: 0, pace: "on_pace", reserve: nil) == .short)
        #expect(GlanceRule.state(percent: 38, pace: "ahead", reserve: -8.2) == .tight)
        #expect(GlanceRule.state(percent: 38, pace: "ahead", reserve: -14.9) == .tight)
        #expect(GlanceRule.state(percent: 38, pace: "ahead", reserve: -15) == .short)
        #expect(GlanceRule.state(percent: 38, pace: "ahead", reserve: nil) == .short)
        #expect(GlanceRule.state(percent: 8, pace: "ahead", reserve: -8) == .short)
        #expect(GlanceRule.state(percent: nil, pace: "on_pace", reserve: nil) == .unknown)
        #expect(GlanceRule.state(percent: 50, pace: nil, reserve: nil) == .unknown)
        #expect(GlanceRule.state(percent: 50, pace: "unknown", reserve: nil) == .unknown)
        #expect(GlanceRule.state(percent: 120, pace: "on_pace", reserve: nil) == .unknown)
        #expect(GlanceRule.state(percent: .nan, pace: "on_pace", reserve: nil) == .unknown)
    }
    @Test func glanceRowsPutTheUrgentWindowFirst() throws {
        let now = QuotaReport.date("2026-12-02T12:00:00Z")!
        let rows = try fixture().glanceRows(at: now)
        #expect(rows.map(\.provider) == ["codex", "codex", "claude", "claude", "claude", "grok"])
        #expect(rows.map(\.label) == ["session", "week", "credits", "week", "session", ""])
        #expect(rows.map(\.glance) == [.short, .tight, .unknown, .lasts, .lasts, .unknown])
        #expect(rows.last?.unavailable == "Sign in to Grok to see usage")
    }
}
