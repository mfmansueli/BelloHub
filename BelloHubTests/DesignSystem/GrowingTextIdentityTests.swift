//
//  GrowingTextIdentityTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// A row that stacks at the accessibility sizes keeps the same words: when a copy takes their place, the Dynamic Type
/// audit reads the swap as text that does not scale (F2-01, F2-11, the date rows of HealthAudit and the field sheet of
/// MoreAudit, 2026-12-03). The rows are the real ones, in a window, and the text grows while they are on the screen.
@MainActor
@Suite("Words keep their identity when the text grows")
struct GrowingTextIdentityTests {
    /// Which words were on the screen at each text size, by an id SwiftUI makes once per view.
    @MainActor
    @Observable
    final class Log {
        var typeSize = DynamicTypeSize.large
        @ObservationIgnored private(set) var seen: [DynamicTypeSize: Set<UUID>] = [:]

        func note(_ id: UUID, at size: DynamicTypeSize) { seen[size, default: []].insert(id) }
    }

    private struct Words: View {
        let log: Log
        @State private var id = UUID()
        @Environment(\.dynamicTypeSize) private var typeSize

        var body: some View {
            Text(verbatim: "Words")
                .onChange(of: typeSize, initial: true) { _, size in log.note(id, at: size) }
        }
    }

    private struct Root: View {
        let log: Log
        let row: AnyView

        var body: some View { row.dynamicTypeSize(log.typeSize) }
    }

    enum Row: String, CaseIterable, Sendable {
        case timeline, dateField, labeledValue, lineWithAction
    }

    private func make(_ row: Row, log: Log) -> AnyView {
        switch row {
        case .timeline:
            AnyView(TimelineRow(day: "3", month: "Dec", date: "3 Dec", dot: .area(.clients)) { Words(log: log) })
        case .dateField:
            AnyView(DateFieldRow(title: Words(log: log), selection: .constant(Date(timeIntervalSince1970: 0)),
                                 identifier: "test.date"))
        case .labeledValue:
            AnyView(LabeledValueRow(label: Text(verbatim: "Label")) { Words(log: log) })
        case .lineWithAction:
            AnyView(LineWithAction(action: .word(Text(verbatim: "Edit"))) { Words(log: log) })
        }
    }

    @Test("The words on the screen at the default size are the ones that grow", arguments: Row.allCases)
    func keepsItsWords(row: Row) async throws {
        FontRegistry.registerAll()
        let scene = try #require(
            UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first, "no window scene"
        )
        let log = Log()
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(x: 0, y: 0, width: 375, height: 800)
        let host = UIHostingController(rootView: Root(log: log, row: make(row, log: log)))
        window.rootViewController = host
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }

        for size in [DynamicTypeSize.large, .accessibility3] {
            log.typeSize = size
            await Wait.untilMain(timeout: .seconds(10)) {
                host.view.layoutIfNeeded()
                return log.seen[size] != nil
            }
        }

        let before = try #require(log.seen[.large])
        let after = try #require(log.seen[.accessibility3])
        #expect(!before.isDisjoint(with: after), "\(row): a copy of the words took their place")
    }
}
