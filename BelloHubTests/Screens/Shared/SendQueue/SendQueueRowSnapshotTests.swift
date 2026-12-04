//
//  SendQueueRowSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The send queue's row (D176) in every snapshot cell (`ComponentSnapshot`): waiting with Send or SMS, late, waiting
/// for days, no phone with Add, later today with its time, done with "I didn't send it" and left behind with "Send
/// anyway", with a long name and a merged line. No cut, split or overlapping word in any language, theme, size or
/// width.
@MainActor
@Suite("SendQueueRow snapshots")
struct SendQueueRowSnapshotTests {
    private static let lia = makeQueueClient(name: "Lia Moura Albuquerque Vasconcelos")
    private static let nina = makeQueueClient(name: "Nina Prado", phone: nil)

    private static func item(
        _ kind: SendQueueKind, client: Client = lia, due: String, merged: [SendQueueKind] = []
    ) -> SendQueueItem {
        var item = SendQueueItem(
            kind: kind, client: client, occurrence: "\(kind.rawValue)\(due)", due: TestClock.date(due)
        )
        item.serviceName = "Limpeza de pele profunda"
        item.visitStart = TestClock.date("2026-10-02 14:00")
        item.mergedKinds = merged
        item.openedAt = TestClock.date("2026-10-01 10:32")
        return item
    }

    private static func card(_ context: SnapshotContext, _ rows: [(SendQueueItem, SendQueueRow.Style)]) -> some View {
        let wording = SendQueueWording(formatters: context.formatters, now: TestClock.now)
        return ListCard(dividerInset: PersonRowMetrics.dividerInset) {
            ForEach(rows, id: \.0.id) { row in
                SendQueueRow(item: row.0, wording: wording, style: row.1) {}
            }
        }
    }

    @Test("Every send queue row fits in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("SendQueueRow")
            .state("waiting, late and no phone") { context in
                Self.card(context, [
                    (Self.item(.reminder, due: "2026-10-01 10:00", merged: [.birthday]), .waiting(.whatsapp)),
                    (Self.item(.aftercare, due: "2026-09-30 12:00"), .waiting(.messages)),
                    (Self.item(.returnDue, due: "2026-09-22 10:00"), .waiting(.whatsapp)),
                    (Self.item(.noShow, client: Self.nina, due: "2026-10-01 10:00"), .waiting(.whatsapp))
                ])
            }
            .state("later, done and left behind") { context in
                Self.card(context, [
                    (Self.item(.howDidItGo, due: "2026-10-01 18:00"), .later),
                    (Self.item(.birthday, due: "2026-10-01 09:00"), .done),
                    (Self.item(.cancelled, due: "2026-09-28 10:00"), .leftBehind)
                ])
            }
            .sweep()
    }
}
