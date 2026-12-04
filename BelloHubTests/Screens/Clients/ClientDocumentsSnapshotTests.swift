//
//  ClientDocumentsSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The record's Documents, plans and habits (D161 A2, D1) and what "+ Add" opens, in every snapshot cell
/// (`ComponentSnapshot`).
@MainActor
@Suite("Client documents snapshots")
struct ClientDocumentsSnapshotTests {
    private let clientID = UUID()

    @Test("Every kind of document fits in every language, theme, text size and width")
    func rows() async {
        let form = makeHealthForm(clientID: clientID)
        let unsigned = makeHealthForm(clientID: clientID, signedAt: nil, filledBy: .professional)
        let documents: [ClientDocument] = [
            .link(.init(id: "l1", formTitle: "Acompanhamento da pele", isShared: true, at: TestClock.days(-1))),
            .link(.init(id: "l2", formTitle: "Formulário de saúde", isShared: false, at: TestClock.days(-1))),
            .answer(.init(id: UUID(), formTitle: "Satisfação", version: 1, at: TestClock.days(-1), isReviewed: false)),
            .answer(.init(id: UUID(), formTitle: "Satisfação", version: 1, at: TestClock.days(-3), isReviewed: true)),
            .healthForm(form), .healthForm(unsigned),
            .consent(makeConsentRecord(clientID: clientID, kind: .photos)),
            .patchTest(PatchTest(
                id: UUID(), clientID: clientID, testedAt: TestClock.days(-40), observedHours: 24, product: "Henna",
                area: nil, result: .mildReaction, notes: nil
            ))
        ]
        await ComponentSnapshot("ClientDocumentRow")
            .state("every kind") { context in
                ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
                    ForEach(documents) { document in
                        ClientDocumentRow(
                            document: document, formatters: context.formatters,
                            isNew: document == .healthForm(form), onOpen: {}
                        )
                    }
                }
            }
            .knownIssue("overlaps", because: SnapshotKnownCause.hiddenMeasure)
            .sweep()
    }

    @Test("What Add opens fits")
    func addChoices() async {
        await ComponentSnapshot("AddChoicesSheet")
            .state("documents") { context in
                AddChoicesSheet(
                    title: "clientRecord.documents.add.title", identifier: "snapshot",
                    choices: [
                        AddChoice(
                            id: "form", title: Text(verbatim: context.string("clientRecord.documents.sendForm")),
                            detail: Text(verbatim: context.string("clientRecord.documents.add.form.detail")),
                            picture: .init(icon: .send, area: .forms), perform: {}
                        )
                    ],
                    onChoose: { _ in }
                )
            }
            .state("about") { context in
                AddChoicesSheet(
                    title: "clientRecord.about.add.title", identifier: "snapshot",
                    choices: KnowledgeSection.allCases.map { section in
                        AddChoice(
                            id: section.id, title: Text(verbatim: section.titleResource.resolved(in: context.locale)),
                            perform: {}
                        )
                    },
                    note: "clientRecord.about.add.note", onChoose: { _ in }
                )
            }
            .sweep()
    }

    @Test("Habits fold into one row and open whole")
    func habits() async {
        let habits = ClientHabits(
            visits: 5, cancelled: 1, noShows: 2, lateCancellations: 0, cancellationRate: 0.2, cancelsOften: false,
            returnsEveryWeeks: 3, usualPeriod: .afternoon, mostBookedService: "Lash lifting", lastVisit: nil,
            reminderResponseDays: nil
        )
        await ComponentSnapshot("HabitsCard")
            .state("folded") { _ in HabitsCard(habits: habits, source: .manual, clientID: clientID) }
            .state("open") { _ in HabitsCard(habits: habits, source: .manual, clientID: clientID, isOpen: true) }
            .sweep()
    }
}
