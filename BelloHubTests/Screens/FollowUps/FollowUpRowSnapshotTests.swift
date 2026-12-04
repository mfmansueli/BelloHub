//
//  FollowUpRowSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// A client of "To contact" in every snapshot cell (`ComponentSnapshot`).
@MainActor
@Suite("FollowUpRow snapshots")
struct FollowUpRowSnapshotTests {
    @Test("A row with one reason, two reasons or set aside fits in every language, theme, text size and width")
    func row() async {
        await ComponentSnapshot("FollowUpRow")
            .state("a reminder") { Self.row([Self.reminder], $0) }
            .state("two reasons") { Self.row([Self.reminder, Self.birthday], $0) }
            .state("set aside") { Self.row([Self.birthday], $0, isSetAside: true) }
            // One button and the ⋯ menu beside it: Book is in the menu now (IN-14).
            .state("not back") { Self.row([Self.notBack], $0) }
            .sweep()
    }

    // MARK: - Helpers

    static let client = makeClient(name: "Maria Aparecida dos Santos")

    static var reminder: FollowUpItem {
        let start = TestClock.date("2026-10-02 17:14")
        var item = FollowUpItem(
            kind: .reminder, clientID: client.id, occurrence: "reminder:1", due: start,
            reason: .reminder(visitStart: start, serviceName: "Glow Facial")
        )
        item.appointmentID = UUID()
        return item
    }

    static var notBack: FollowUpItem {
        FollowUpItem(
            kind: .notBack, clientID: client.id, occurrence: "notBack:1", due: TestClock.now,
            reason: .notBack(daysSinceLastVisit: 90)
        )
    }

    static var birthday: FollowUpItem {
        FollowUpItem(
            kind: .birthday, clientID: client.id, occurrence: "birthday:1", due: TestClock.now,
            reason: .birthday(date: TestClock.now, isToday: false)
        )
    }

    static func row(_ items: [FollowUpItem], _ context: SnapshotContext, isSetAside: Bool = false) -> some View {
        FollowUpRow(
            row: FollowUpQueue.Row(client: client, items: items), formatters: context.formatters,
            isSetAside: isSetAside, onAction: { _ in }, onBook: { _ in }, onMarkSent: { _ in }, onSnooze: { _ in },
            onDismiss: { _ in }, onRestore: { _ in }, onFinishClosing: { _ in }
        )
    }
}
