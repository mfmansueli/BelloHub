//
//  ClientCoverSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The record's cover (D161) in every snapshot cell: its words on the mist and over a photo, the actions and the two
/// notices, with the longest name, labels and lists.
@MainActor
@Suite("Client cover snapshots")
struct ClientCoverSnapshotTests {
    private static let labels: [ClientProfileChip] = [
        .tag("Prefers appointments in the late afternoon"), .cancelsOften, .noShows(3), .onlineBookingStopped, .archived
    ]

    private func words(
        _ context: SnapshotContext, line: ClientCoverLine, suggestedReturn: Date? = nil, onPhoto: Bool
    ) -> some View {
        ClientCoverWords(
            client: makeListedClient(name: "Maria Aparecida dos Santos Oliveira"), line: line,
            suggestedReturn: suggestedReturn, chips: Self.labels, formatters: context.formatters, now: TestClock.now,
            onPhoto: onPhoto, onEdit: {}, onOpenLast: { _ in }
        )
        .background(onPhoto ? CoverPalette.shade : Palette.bg)
    }

    @Test("The words keep every label inside the screen, however long")
    func cover() async {
        await ComponentSnapshot("ClientCoverWords")
            .state("on the mist, last time", inset: 0) { context in
                words(
                    context, line: .last(.written(makeVisitSummary(performedAt: TestClock.days(-40)))),
                    suggestedReturn: TestClock.days(3), onPhoto: false
                )
            }
            .state("over a photo, today", inset: 0) { context in
                words(context, line: .today(at: TestClock.now, service: "Deep cleansing facial"), onPhoto: true)
            }
            .state("over a photo, booked", inset: 0) { context in
                words(context, line: .next(at: TestClock.days(5), isConfirmed: true), onPhoto: true)
            }
            .sweep()
    }

    @Test("The actions and the notices fit in every language, theme, text size and width")
    func actionsAndNotices() async {
        let care = ImportantToKnow(
            allergies: ["Latex", "Acrylates", "Fragrance"], sensitivities: ["Sensitive eyelids", "Strong scents"],
            note: nil
        )
        let news = ClientNews.Line.several(count: 3, kinds: [.checkin, .healthForm, .formAnswer])
        let step = ClientRecordNextStep(primary: .book, secondary: [.registerVisit])
        await ComponentSnapshot("ClientCoverActions")
            .state("four actions") { _ in
                ClientCoverActions(step: step, phone: "+49 30 123") { _ in }
            }
            .state("no phone") { _ in
                ClientCoverActions(step: step, phone: nil) { _ in }
            }
            .state("care and news") { context in
                ClientCoverNotices(
                    important: care, news: news, formatters: context.formatters, now: TestClock.now,
                    onOpenAbout: {}, onOpenNews: { _ in }
                )
            }
            .sweep()
    }
}
