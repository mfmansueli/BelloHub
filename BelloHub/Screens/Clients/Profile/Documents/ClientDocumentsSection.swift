//
//  ClientDocumentsSection.swift
//  BelloHub
//

import SwiftUI

/// "Documents" (A23a, CV-DO1, D304): everything on paper or sent, in two parts. "Waiting on the client · N" (a link
/// not answered, a patch test to read later), with "Remind" on each row and the Expired chip with "Send again" only
/// on an ended link; then "On file · N" with the filter once it is long (D188 H2). What came and she has not opened
/// carries a dot in its place. "Add" sits in the corner of the first title and opens the native menu (F7, CV-DO2).
/// The health form's row says when to review it (decision 3); "Export record (PDF)" is a quiet link at the end.
/// While it loads it shows the list's shape (CV-DO4); empty, the brand art (CV-DO3).
///
/// The sheets and the review rule belong to `ClientHealthViewModel`. A kept paper, file or patch test (one still
/// waiting for its result too, A23f) opens its read-only detail first (`DocumentDetailSheet`), with Edit in the corner.
struct ClientDocumentsSection: View {
    let forms: [HealthForm]
    let formatters: Formatters
    /// Health forms arrived and not opened yet: their rows carry the dot.
    var newFormIDs: Set<UUID> = []
    var links: [ClientFormLinkStatus] = []
    var answers: [ClientFormAnswerLine] = []
    let actions: ClientDocumentActions

    @State private var health: ClientHealthViewModel
    @State private var keptFilter: ClientDocumentKind?
    @State private var detail: DocumentDetail?
    /// The detail's Edit, run once the detail is gone.
    @State private var editAfterDetail: (() -> Void)?
    @State private var reminding: RemindedLink?
    @State private var paperStart: FormImportStart?
    @State private var importing: PaperImport?
    @State private var sending: PaperSend?
    @Environment(NotificationService.self) private var notifications: NotificationService?
    /// Its revision moves when something was filed from outside this section (client mode, a consent signed by link
    /// whose signed copy was opened, D231), so the papers are read again.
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
            .belloSheet(item: $model.patchSheet, onDismiss: sheetClosed) { sheet in PatchTestSheet(viewModel: sheet) }
            .belloSheet(item: $model.consentSheet, onDismiss: sheetClosed) { sheet in
                ConsentRecordSheet(viewModel: sheet)
            }
            .belloSheet(item: $model.fileSheet, onDismiss: sheetClosed) { sheet in ClientFileSheet(viewModel: sheet) }
            .belloSheet(item: $detail, onDismiss: detailClosed) { detail in
                DocumentDetailSheet(detail: detail, clientID: health.clientID, formatters: formatters) {
                    editAfterDetail = { edit(detail) }
                }
            }
            .belloSheet(item: $reminding, onDismiss: actions.changed) { link in
                FormSendSheet(clientID: health.clientID, linkID: link.id, remindsAtOnce: true)
                    .toastHost(inPresentation: true)
            }
            .formImportSourcePicker(start: $paperStart) { importing = PaperImport(pick: $0) }
            .belloSheet(item: $importing) { paper in
                FormImportView(pick: paper.pick) { saved in sending = PaperSend(saved: saved) }
            }
            .belloSheet(item: $sending, onDismiss: actions.changed) { send in
                FormSendSheet(clientID: health.clientID, formID: send.formID, healthChosen: send.isHealth) { _, _, _ in
                    EmptyView()
                }
                .toastHost(inPresentation: true)
            }
    }

    @ViewBuilder
    private var content: some View {
        let groups = groups
        VStack(alignment: .leading, spacing: Spacing.row) {
            if !health.hasLoaded, health.errorMessage == nil {
                SkeletonList(rows: 3)
                    .accessibilityIdentifier("clientRecord.documents.loading")
            } else if health.errorMessage != nil, groups.isEmpty {
                // The documents' own words: the shared model's message names the health record (CV-DO4).
                FailureNotice(
                    message: String(interface: LocalizedStringResource("clientRecord.documents.loadFailed")),
                    retry: health.reload
                )
                    .accessibilityIdentifier("clientRecord.documents.error")
            } else if groups.isEmpty {
                HStack {
                    Spacer()
                    addMenu
                }
                EmptyState(
                    icon: .document, title: Text("clientRecord.documents.empty.title"),
                    message: Text("clientRecord.documents.empty.message")
                )
                .emptyRecordPart()
            } else {
                list(groups)
            }
            FooterNote(text: "clientRecord.documents.own.private", icon: .lock)
                .padding(.horizontal, Spacing.xs)
        }
        .padding(.top, Spacing.sm)
    }

    // MARK: - List

    @ViewBuilder
    private func list(_ groups: ClientDocumentGroups) -> some View {
        if !groups.waiting.isEmpty {
            SectionHeader(
                // Spoken without the " · " (W8 audit), like every count line.
                title: Text(spoken: LocalizedStringResource(
                    "clientRecord.documents.waitingCount",
                    defaultValue: "Waiting on the client · \(groups.waiting.count)"
                ), locale: locale),
                trailing: .control(AnyView(addMenu)), placement: .inline
            )
            card(groups.waiting, groups: groups)
        }
        if !groups.kept.isEmpty {
            SectionHeader(
                title: Text(spoken: LocalizedStringResource(
                    "clientRecord.documents.keptCount", defaultValue: "On file · \(groups.kept.count)"
                ), locale: locale),
                trailing: keptTrailing(groups), placement: .inline
            )
            card(KeptFilterRules.filtered(groups.kept, by: keptFilter), groups: groups)
        }
        exportLink
    }

    /// The filter once Kept is long; with nothing waiting, Add joins it in the corner of this first title.
    private func keptTrailing(_ groups: ClientDocumentGroups) -> SectionHeader.Trailing {
        let filters = KeptFilterRules.showsFilter(groups.kept)
        let adds = groups.waiting.isEmpty
        guard filters || adds else { return .none }
        return .control(AnyView(HStack(spacing: Spacing.md) {
            if filters { keptFilterMenu(groups.kept) }
            if adds { addMenu }
        }))
    }

    private func card(_ documents: [ClientDocument], groups: ClientDocumentGroups) -> some View {
        ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
            ForEach(documents) { document in
                ClientDocumentRow(
                    document: document, title: ClientDocumentWording.title(of: document, locale: locale),
                    line: ClientDocumentWording.line(
                        of: document, formatters: formatters, locale: locale, review: health.reviewStatus, now: Date()
                    ),
                    isNew: groups.isNew(document), end: end(of: document)
                ) {
                    open(document)
                }
            }
        }
    }

    /// "Remind" on a link that still opens, "Send again" on one that ended (CV-DO1).
    private func end(of document: ClientDocument) -> ClientDocumentRow.End? {
        guard case .link(let link) = document else { return nil }
        let status = FormLinkStatusRules.status(of: link.link, answerIsNew: nil, now: Date())
        if status == .expired { return .sendAgain { actions.openLink(link.id) } }
        return .remind { reminding = RemindedLink(id: link.link.id) }
    }

    /// Decision 3: Export's one home is here, as a quiet link at the end; the ⋯ menu keeps its shortcut.
    private var exportLink: some View {
        Button(action: actions.export) {
            Label { Text("clientRecord.documents.exportPDF") } icon: { Image(icon: .share) }
        }
        .buttonStyle(.belloLink)
        .frame(minHeight: Spacing.touchTarget)
        .padding(.horizontal, Spacing.xs)
        .accessibilityIdentifier("clientRecord.documents.export")
    }

    private var addMenu: some View {
        // In a section title, not a toolbar: the label takes the 44 pt target (W8 audit).
        AddMenu(identifier: "clientRecord.documents.add", fillsTarget: true) {
            ClientDocumentAddItems(
                showsIntelligence: showsIntelligence, canScan: FormImportSourcePicker.canScan(),
                onPaper: { paperStart = $0 }, actions: actions,
                onSignedPaper: { health.startConsent() }, onFile: { health.startFile() },
                onPatchTest: { health.startPatchTest() }
            )
        }
    }

    private var showsIntelligence: Bool {
        AppleIntelligenceFormDraftModel.make().availability(for: locale).showsIntelligence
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

    private func open(_ document: ClientDocument) {
        switch document {
        case .link(let link): actions.openLink(link.id)
        case .healthForm(let form): actions.openForm(form.id)
        case .answer(let answer): actions.openAnswer(answer.id)
        case .consent(let consent):
            if consent.source.isSignedByClient, let openCopy = actions.openConsentCopy {
                openCopy(consent.id)
            } else {
                detail = .paper(consent)
            }
        // A test still waiting for its result reads first too (A23f): its facts say "See later", and Edit in the
        // corner is where she notes the result.
        case .patchTest(let test): detail = .patchTest(test)
        case .file(let file): detail = .file(health.markSeen(file))
        }
    }

    private func edit(_ detail: DocumentDetail) {
        switch detail {
        case .paper(let consent): health.open(consent)
        case .file(let file): health.open(file)
        case .patchTest(let test): health.open(test)
        }
    }

    /// Edit from the detail opens its editor once the detail is gone; otherwise the record reads again (a file seen).
    private func detailClosed() {
        if let editAfterDetail {
            self.editAfterDetail = nil
            editAfterDetail()
        } else {
            health.reload()
            actions.changed()
        }
    }

    private func sheetClosed() {
        health.reload()
        actions.changed()
        // A patch test saved with "See later" gets its reminder; one she read loses it.
        if let notifications { Task { await notifications.reschedule() } }
    }
}

extension ClientDocumentsSection {
    /// The waiting link whose "Remind" she tapped.
    struct RemindedLink: Identifiable {
        let id: UUID
    }

    /// What she picked behind "From paper", for the import sheet.
    struct PaperImport: Identifiable {
        let id = UUID()
        let pick: Result<FormImportSource, FormTextReadError>
    }

    /// The form she just made from her paper, sent to this client next ("send it or do it now", F7).
    struct PaperSend: Identifiable {
        let id = UUID()
        let formID: UUID?
        let isHealth: Bool

        init(saved: FormImportSaved) {
            switch saved {
            case .form(let form):
                formID = form.id
                isHealth = false
            case .health:
                formID = nil
                isHealth = true
            }
        }
    }
}
