//
//  ClientDocumentsSection.swift
//  BelloHub
//

import SwiftUI

/// "Documents" (D161 D1): everything on paper or sent, as one list. What waits comes first (the client's answer, or a
/// patch test she will read later), then what came and she has not looked at (answers, health forms, files the client
/// sent), then what is kept, with the History filter at the end of its title once it is long (D188 H2); "Add document"
/// at the top opens the Add sheet in two parts (H2.1); Export ends it. When the health form should be asked again, that
/// line is at the top; otherwise it follows the list. Each row has its kind's icon (H3).
///
/// The sheets and the review rule belong to `ClientHealthViewModel`, which also backs the health form answer page that
/// a health form row opens (D173). Documents is the one place for her papers: the "Health and consents" folder is gone.
struct ClientDocumentsSection: View {
    let forms: [HealthForm]
    let formatters: Formatters
    /// Health forms arrived and not opened yet: their rows say "To see".
    var newFormIDs: Set<UUID> = []
    var links: [ClientFormLinkStatus] = []
    var answers: [ClientFormAnswerLine] = []
    let actions: ClientDocumentActions

    @State private var health: ClientHealthViewModel
    @State private var showsAdd = false
    @State private var keptFilter: ClientDocumentKind?
    @Environment(NotificationService.self) private var notifications: NotificationService?
    /// Its revision moves when something was filed from outside this section (client mode, P4, saves through
    /// `ClientModeSaver`, which reloads it; a consent signed by link whose signed copy was opened, D231), so the papers
    /// are read again.
    @Environment(FormResponseService.self) private var responses: FormResponseService?
    @Environment(\.locale) private var locale

    init(
        forms: [HealthForm], formatters: Formatters, health: @autoclosure () -> ClientHealthViewModel,
        newFormIDs: Set<UUID> = [], links: [ClientFormLinkStatus] = [], answers: [ClientFormAnswerLine] = [],
        actions: ClientDocumentActions
    ) {
        self.forms = forms
        self.formatters = formatters
        _health = State(initialValue: health())
        self.newFormIDs = newFormIDs
        self.links = links
        self.answers = answers
        self.actions = actions
    }

    private var groups: ClientDocumentGroups {
        ClientDocumentGroups(
            links: links, forms: forms, newFormIDs: newFormIDs, answers: answers,
            papers: health.consents.map(ClientDocument.consent) + health.patchTests.map(ClientDocument.patchTest),
            files: health.clientFiles
        )
    }

    var body: some View {
        @Bindable var model = health
        content
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("clientRecord.documents")
            .task { await health.load() }
            .onChange(of: responses?.revision) { health.reload() }
            .modifier(AddChoicesPresenter(
                isPresented: $showsAdd, title: "clientRecord.documents.add.title",
                identifier: "clientRecord.documents.add", groups: addGroups
            ))
            .belloSheet(item: $model.patchSheet, onDismiss: sheetClosed) { sheet in PatchTestSheet(viewModel: sheet) }
            .belloSheet(item: $model.consentSheet, onDismiss: sheetClosed) { sheet in
                ConsentRecordSheet(viewModel: sheet)
            }
            .belloSheet(item: $model.fileSheet, onDismiss: sheetClosed) { sheet in ClientFileSheet(viewModel: sheet) }
    }

    @ViewBuilder
    private var content: some View {
        let groups = groups
        VStack(alignment: .leading, spacing: Spacing.row) {
            if groups.isEmpty {
                EmptyState(
                    icon: .document, title: Text("clientRecord.documents.empty.title"),
                    message: Text("clientRecord.documents.empty.message"),
                    actions: [
                        .secondary(Text("common.add"), icon: .plus, id: "clientRecord.documents.add") {
                            showsAdd = true
                        }
                    ]
                )
                .emptyRecordPart()
            } else {
                list(groups)
            }
            exportCard
            FooterNote(text: "clientRecord.documents.own.private", icon: .lock)
                .padding(.horizontal, Spacing.xs)
        }
        .padding(.top, Spacing.sm)
    }

    // MARK: - List

    @ViewBuilder
    private func list(_ groups: ClientDocumentGroups) -> some View {
        if case .due(let dueAt)? = health.reviewStatus { reviewDue(dueAt) }
        AddLinkButton(title: "clientRecord.documents.add.title", identifier: "clientRecord.documents.add") {
            showsAdd = true
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        if !groups.waiting.isEmpty {
            SectionHeader(title: Text("clientRecord.documents.waitingAll"), placement: .inline)
            card(groups.waiting)
        }
        if !groups.toSee.isEmpty {
            SectionHeader(title: Text("clientRecord.timeline.toSee"), placement: .inline)
            card(groups.toSee)
        }
        if !groups.kept.isEmpty {
            SectionHeader(
                title: Text("clientRecord.documents.kept"),
                trailing: KeptFilterRules.showsFilter(groups.kept)
                    ? .control(AnyView(keptFilterMenu(groups.kept))) : .none,
                placement: .inline
            )
            card(KeptFilterRules.filtered(groups.kept, by: keptFilter))
        }
        if !isReviewDue, health.reviewStatus != nil { reviewLine.padding(.horizontal, Spacing.xs) }
    }

    private func card(_ documents: [ClientDocument]) -> some View {
        ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
            ForEach(documents) { document in
                ClientDocumentRow(document: document, formatters: formatters, isNew: isNew(document)) {
                    open(document)
                }
            }
        }
    }

    private var isReviewDue: Bool { health.reviewStatus?.isDue == true }

    /// Amber, at the top: the form to ask for again. It opens the one she has.
    private func reviewDue(_ dueAt: Date) -> some View {
        let words = LocalizedStringResource(
            "clientRecord.documents.reviewDue",
            defaultValue: "Health form: review was due on \(formatters.shortDate(dueAt))"
        )
        return ActionLine(
            text: Text(spoken: words, locale: locale), isFilled: true, identifier: "clientRecord.documents.review"
        ) {
            if let newest = forms.max(by: { ($0.signedAt ?? .distantPast) < ($1.signedAt ?? .distantPast) }) {
                actions.openForm(newest.id)
            }
        }
    }

    private var reviewLine: some View {
        HealthReviewLine(months: health.reviewMonths, status: health.reviewStatus, formatters: formatters)
    }

    private var exportCard: some View {
        ListCard(dividerInset: Spacing.md) {
            Button(action: actions.export) {
                ListRowContent(title: Text("clientProfile.record.export"), accessories: [.chevron]) {
                    IconTile(icon: .share, area: .rest)
                } details: {
                    Text("clientRecord.documents.export.detail")
                }
                .padding(Spacing.md)
                .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.belloRow)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("clientRecord.documents.export")
        }
        .padding(.top, Spacing.row)
    }

    // MARK: - Actions

    /// The Kept filter: the same menu as History, with only the kinds she keeps (D188 H2).
    private func keptFilterMenu(_ kept: [ClientDocument]) -> some View {
        FilterMenu(
            selection: $keptFilter, all: nil, options: KeptFilterRules.kinds(in: kept).map(Optional.some),
            label: { kind in kind.map { Text($0.filterTitle) } ?? Text("clientRecord.timeline.filter.all") },
            identifier: "clientRecord.documents.filter",
            optionIdentifier: { "clientRecord.documents.filter.\($0?.rawValue ?? "all")" }
        )
    }

    /// The Add sheet in two parts (D188 H2.1): what the client does on her phone, and what she keeps here. "Ask for a
    /// signature" is there only once consents by link exist (F6 wires `askSignature`).
    private func addGroups() -> [AddChoiceGroup] {
        var phone = [
            AddChoice(
                id: "clientRecord.documents.sendForm", title: Text("clientRecord.documents.sendForm"),
                detail: Text("clientRecord.documents.add.form.detailRequests"),
                picture: .init(icon: .send, area: .forms), perform: actions.sendForm
            )
        ]
        if let askSignature = actions.askSignature {
            phone.append(AddChoice(
                id: "clientRecord.documents.askSignature", title: Text("clientRecord.documents.askSignature"),
                detail: Text("clientRecord.documents.add.askSignature.detail"),
                picture: .init(icon: ClientDocumentKind.consent.icon, area: .forms), perform: askSignature
            ))
        }
        var here: [AddChoice] = []
        if let fillHere = actions.fillHere {
            // F7 (P4): done now, on her iPhone, in client mode; first in "On your iPhone".
            here.append(AddChoice(
                id: "clientRecord.documents.fillForm", title: Text("clientRecord.documents.fillForm"),
                detail: Text("clientRecord.documents.add.fillForm.detail"),
                picture: .init(icon: ClientDocumentKind.form.icon, area: .forms), perform: { fillHere(.questions) }
            ))
            here.append(AddChoice(
                id: "clientRecord.documents.signConsent", title: Text("clientRecord.documents.signConsent"),
                detail: Text("clientRecord.documents.add.signConsent.detail"),
                picture: .init(icon: ClientDocumentKind.consent.icon, area: .forms), perform: { fillHere(.consent) }
            ))
        }
        here += [
            AddChoice(
                id: "clientRecord.documents.addConsent", title: Text("clientRecord.documents.signedPaper"),
                detail: Text("clientRecord.documents.add.signedPaper.detail"),
                picture: .init(icon: ClientDocumentKind.consent.icon, area: .forms), perform: { health.startConsent() }
            ),
            AddChoice(
                id: "clientRecord.documents.addFile", title: Text("clientRecord.documents.file"),
                detail: Text("clientRecord.documents.add.file.detail"),
                picture: .init(icon: ClientDocumentKind.file.icon, area: .forms), perform: { health.startFile() }
            ),
            AddChoice(
                id: "clientRecord.documents.recordPatchTest", title: Text("clientRecord.documents.patchTest"),
                detail: Text("clientRecord.documents.add.patchTest.detailShort"),
                picture: .init(icon: ClientDocumentKind.patchTest.icon, area: .forms),
                perform: { health.startPatchTest() }
            )
        ]
        return [
            AddChoiceGroup(id: "phone", title: Text("clientRecord.documents.add.part.phone"), choices: phone),
            AddChoiceGroup(id: "here", title: Text("clientRecord.documents.add.part.here"), choices: here)
        ]
    }

    private func open(_ document: ClientDocument) {
        switch document {
        case .link(let link): actions.openLink(link.id)
        case .healthForm(let form): actions.openForm(form.id)
        case .answer(let answer): actions.openAnswer(answer.id)
        case .consent(let consent):
            if consent.source.isSignedByClient, let openCopy = actions.openConsentCopy { openCopy(consent.id) } else {
                health.open(consent)
            }
        case .patchTest(let test): health.open(test)
        case .file(let file): health.open(file)
        }
    }

    private func isNew(_ document: ClientDocument) -> Bool {
        if case .healthForm(let form) = document { newFormIDs.contains(form.id) } else { false }
    }

    private func sheetClosed() {
        health.reload()
        actions.changed()
        // A patch test saved with "See later" gets its reminder; one she read loses it.
        if let notifications { Task { await notifications.reschedule() } }
    }
}
