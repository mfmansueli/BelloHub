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
    private let pdf = ConsentDocument(
        kind: .file, fileName: "laudo-dermatologico-novembro.pdf", contentType: "com.adobe.pdf", data: Data([1])
    )

    @Test("Every kind of document fits in every language, theme, text size and width")
    func rows() async {
        let form = makeHealthForm(clientID: clientID)
        let unsigned = makeHealthForm(clientID: clientID, signedAt: nil, filledBy: .professional)
        let documents: [ClientDocument] = [
            .link(.init(
                id: "l1", formTitle: "Acompanhamento da pele", isShared: true, at: TestClock.days(-1),
                link: FormLinkRules.opened(
                    makeFormLink(createdAt: TestClock.days(-1), sharedAt: TestClock.days(-1)), at: TestClock.days(0)
                )
            )),
            .link(.init(
                id: "l2", formTitle: "Formulário de saúde", isShared: false, at: TestClock.days(-1),
                link: makeFormLink(createdAt: TestClock.days(-1))
            )),
            // P6: expired with nothing back, its chip and its line.
            .link(.init(
                id: "l3", formTitle: "Satisfação", isShared: true, at: TestClock.days(-32),
                link: makeFormLink(createdAt: TestClock.days(-32), sharedAt: TestClock.days(-32))
            )),
            .answer(.init(id: UUID(), formTitle: "Satisfação", version: 1, at: TestClock.days(-1), isReviewed: false)),
            .answer(.init(id: UUID(), formTitle: "Satisfação", version: 1, at: TestClock.days(-3), isReviewed: true)),
            .healthForm(form), .healthForm(unsigned),
            .consent(makeConsentRecord(clientID: clientID, kind: .photos)),
            .patchTest(PatchTest(
                id: UUID(), clientID: clientID, testedAt: TestClock.days(-40), observedHours: 24, product: "Henna",
                area: nil, result: .mildReaction, notes: nil
            )),
            // D188: a test seen later, a file she keeps and one the client sent.
            .patchTest(PatchTest(
                id: UUID(), clientID: clientID, testedAt: TestClock.days(-1), observedHours: 48,
                product: "Tintura de sobrancelha", area: nil, result: nil, notes: nil
            )),
            .file(ClientFile(
                clientID: clientID, createdAt: TestClock.days(-5), label: "Exame de sangue", document: pdf
            )),
            .file(ClientFile(clientID: clientID, createdAt: TestClock.days(-1), fromClient: true, document: pdf))
        ]
        await ComponentSnapshot("ClientDocumentRow")
            .state("every kind") { context in
                ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
                    ForEach(documents) { document in
                        Self.row(document, isNew: document == .healthForm(form), context)
                    }
                }
            }
            .sweep()
    }

    /// The row as Documents builds it: its title, its line, and Remind or Send again on a link.
    private static func row(_ document: ClientDocument, isNew: Bool, _ context: SnapshotContext) -> ClientDocumentRow {
        ClientDocumentRow(
            document: document,
            title: ClientDocumentWording.title(of: document, locale: context.locale),
            line: ClientDocumentWording.line(
                of: document, formatters: context.formatters, locale: context.locale,
                review: .current(dueAt: TestClock.days(150)), now: TestClock.now
            ),
            isNew: isNew, end: end(of: document), onOpen: {}
        )
    }

    /// A waiting link ends in Remind, an expired one in Send again (CV-DO1).
    private static func end(of document: ClientDocument) -> ClientDocumentRow.End? {
        guard case .link(let link) = document, link.isShared else { return nil }
        return link.link.sharedAt.map { $0 < TestClock.days(-30) } == true ? .sendAgain {} : .remind {}
    }

    @Test("What Add opens fits")
    func addChoices() async {
        await ComponentSnapshot("AddChoicesSheet")
            .state("documents") { context in
                AddChoicesSheet(
                    title: "clientRecord.documents.add.title", identifier: "snapshot",
                    groups: [AddChoiceGroup(id: "all", choices: [
                        AddChoice(
                            id: "form", title: Text(verbatim: context.string("clientRecord.documents.sendForm")),
                            detail: Text(verbatim: context.string("clientRecord.documents.add.form.detail")),
                            picture: .init(icon: .send, area: .forms), perform: {}
                        )
                    ])],
                    onChoose: { _ in }
                )
            }
            .state("about") { context in
                AddChoicesSheet(
                    title: "clientRecord.about.add.title", identifier: "snapshot",
                    groups: [AddChoiceGroup(id: "all", choices: KnowledgeSection.allCases.map { section in
                        AddChoice(
                            id: section.id, title: Text(verbatim: section.titleResource.resolved(in: context.locale)),
                            perform: {}
                        )
                    })],
                    note: "clientRecord.about.add.note", onChoose: { _ in }
                )
            }
            .sweep()
    }

    @Test("Documents' Add in two parts fits (D188)")
    func addInTwoParts() async {
        await ComponentSnapshot("AddChoicesSheet")
            .state("documents in two parts") { context in
                AddChoicesSheet(
                    title: "clientRecord.documents.add.title", identifier: "snapshot",
                    groups: [
                        AddChoiceGroup(
                            id: "phone", title: Text("clientRecord.documents.add.part.phone"), choices: [
                                choice(context, "clientRecord.documents.sendForm",
                                       "clientRecord.documents.add.form.detailRequests", icon: .send)
                            ]
                        ),
                        AddChoiceGroup(
                            id: "here", title: Text("clientRecord.documents.add.part.here"), choices: [
                                choice(context, "clientRecord.documents.signedPaper",
                                       "clientRecord.documents.add.signedPaper.detail", icon: .signature),
                                choice(context, "clientRecord.documents.file",
                                       "clientRecord.documents.add.file.detail", icon: .paperclip),
                                choice(context, "clientRecord.documents.patchTest",
                                       "clientRecord.documents.add.patchTest.detailShort", icon: .drop)
                            ]
                        )
                    ],
                    onChoose: { _ in }
                )
            }
            .sweep()
    }

    @Test("Kept's title with its filter fits")
    func keptFilter() async {
        await ComponentSnapshot("KeptFilter")
            .state("title with filter") { _ in
                SectionHeader(
                    title: Text("clientRecord.documents.kept"),
                    trailing: .control(AnyView(FilterMenu(
                        selection: .constant(ClientDocumentKind?.some(.file)), all: nil,
                        options: ClientDocumentKind.allCases.map(Optional.some),
                        label: { kind in
                            kind.map { Text($0.filterTitle) } ?? Text("clientRecord.timeline.filter.all")
                        },
                        identifier: "snapshot.filter", optionIdentifier: { _ in "snapshot.option" }
                    ))),
                    placement: .inline
                )
            }
            .sweep()
    }

    private func choice(
        _ context: SnapshotContext, _ title: String, _ detail: String, icon: Icon
    ) -> AddChoice {
        AddChoice(
            id: title, title: Text(verbatim: context.string(title)), detail: Text(verbatim: context.string(detail)),
            picture: .init(icon: icon, area: .forms), perform: {}
        )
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
    @Test("A kept paper, file and patch test open read-only and fit (D305, CV-DO5–DO7)")
    func paperDetail() async {
        var paper = makeConsentRecord(clientID: clientID, kind: .treatment)
        paper.label = "Termo de consentimento do peeling químico"
        paper.document = pdf
        let file = ClientFile(
            clientID: clientID, createdAt: TestClock.days(-5), label: "Exame de sangue", document: pdf
        )
        let reaction = PatchTest(
            id: UUID(), clientID: clientID, testedAt: TestClock.days(-2), observedHours: 48,
            product: "Tintura de sobrancelha", area: "Atrás da orelha", result: .reaction, notes: "Vermelhidão leve"
        )
        await ComponentSnapshot("DocumentDetailFacts")
            .state("paper") { context in self.detail(.paper(paper), context) }
            .state("file") { context in self.detail(.file(file), context) }
            .state("patch test with a reaction") { context in self.detail(.patchTest(reaction), context) }
            .sweep()
    }

    /// The sheet's facts, not the sheet: its NavigationStack and PDF view cannot be flattened by the renderer.
    private func detail(_ detail: DocumentDetail, _ context: SnapshotContext) -> DocumentDetailFacts {
        DocumentDetailFacts(detail: detail, formatters: context.formatters)
    }

    @Test("Keep on record's place row fits (CV-RE3)")
    func keepOnRecordPlace() async {
        await ComponentSnapshot("KeepOnRecordPlaceRow")
            .state("allergies") { context in
                let title = KnowledgeSection.allergies.titleResource.resolved(in: context.locale)
                return KeepOnRecordPlaceRow(title: Text(verbatim: title))
            }
            .state("a long field") { _ in
                KeepOnRecordPlaceRow(title: Text(verbatim: "Cuidados em casa recomendados depois do procedimento"))
            }
            .sweep()
    }
}
