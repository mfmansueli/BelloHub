//
//  ClientDocumentsSection.swift
//  BelloHub
//

import SwiftUI

/// "Documents" (D161 D1): everything on paper or sent, as one list. What waits for the client's answer comes first,
/// then what came and she has not looked at, then what is kept; one Add offers the three things she can add; Export
/// ends it. When the health form should be asked again, that line is at the top; otherwise it follows the list.
///
/// The sheets and the review rule belong to `ClientHealthViewModel`, which also backs the health form answer page that
/// a health form row opens (D172). Documents is the one place for her papers: the "Health and consents" folder is gone.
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
            papers: health.consents.map(ClientDocument.consent) + health.patchTests.map(ClientDocument.patchTest)
        )
    }

    var body: some View {
        @Bindable var model = health
        content
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("clientRecord.documents")
            .task { await health.load() }
            .modifier(AddChoicesPresenter(
                isPresented: $showsAdd, title: "clientRecord.documents.add.title",
                identifier: "clientRecord.documents.add", choices: choices
            ))
            .belloSheet(item: $model.patchSheet, onDismiss: sheetClosed) { sheet in PatchTestSheet(viewModel: sheet) }
            .belloSheet(item: $model.consentSheet, onDismiss: sheetClosed) { sheet in
                ConsentRecordSheet(viewModel: sheet)
            }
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
        if !groups.waiting.isEmpty {
            SectionHeader(title: Text("clientRecord.documents.waiting"), placement: .inline)
            card(groups.waiting)
        }
        if !groups.toSee.isEmpty {
            SectionHeader(title: Text("clientRecord.timeline.toSee"), placement: .inline)
            card(groups.toSee)
        }
        // Always there, so Add keeps its place while nothing is kept yet.
        SectionHeader(
            title: Text("clientRecord.documents.kept"),
            trailing: .add(identifier: "clientRecord.documents.add") { showsAdd = true }, placement: .inline
        )
        if !groups.kept.isEmpty { card(groups.kept) }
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

    private func choices() -> [AddChoice] {
        [
            AddChoice(
                id: "clientRecord.documents.sendForm", title: Text("clientRecord.documents.sendForm"),
                detail: Text("clientRecord.documents.add.form.detail"), picture: .init(icon: .send, area: .forms),
                perform: actions.sendForm
            ),
            AddChoice(
                id: "clientRecord.documents.addConsent", title: Text("health.consent.add"),
                detail: Text("clientRecord.documents.add.consent.detail"),
                picture: .init(icon: .checkCircle, area: .forms), perform: { health.startConsent() }
            ),
            AddChoice(
                id: "clientRecord.documents.recordPatchTest", title: Text("health.patch.record"),
                detail: Text("clientRecord.documents.add.patchTest.detail"),
                picture: .init(icon: .drop, area: .forms), perform: { health.startPatchTest() }
            )
        ]
    }

    private func open(_ document: ClientDocument) {
        switch document {
        case .link(let link): actions.openLink(link.id)
        case .healthForm(let form): actions.openForm(form.id)
        case .answer(let answer): actions.openAnswer(answer.id)
        case .consent(let consent): health.open(consent)
        case .patchTest(let test): health.open(test)
        }
    }

    private func isNew(_ document: ClientDocument) -> Bool {
        if case .healthForm(let form) = document { newFormIDs.contains(form.id) } else { false }
    }

    private func sheetClosed() {
        health.reload()
        actions.changed()
    }
}
