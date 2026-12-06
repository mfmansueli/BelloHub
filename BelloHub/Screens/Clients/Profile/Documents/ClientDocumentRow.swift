//
//  ClientDocumentRow.swift
//  BelloHub
//

import SwiftUI

/// One document of the client (D1): its kind's icon (D188 H3), what it is, when, and its state as a chip under it
/// (ROW-1).
struct ClientDocumentRow: View {
    let document: ClientDocument
    let formatters: Formatters
    var isNew = false
    let onOpen: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        switch document {
        case .link(let link): linkRow(link)
        case .healthForm(let form): formRow(form)
        case .answer(let answer): answerRow(answer)
        case .consent(let consent):
            ConsentRecordRow(record: consent, formatters: formatters, identifier: identifier,
                             action: onOpen)
        case .patchTest(let test):
            PatchTestRow(patchTest: test, formatters: formatters, identifier: identifier,
                         action: onOpen)
        case .file(let file):
            ClientFileRow(file: file, formatters: formatters, identifier: identifier, action: onOpen)
        }
    }

    private var identifier: String { "clientRecord.documents.\(document.id)" }

    // MARK: - Kinds

    private func linkRow(_ link: ClientFormLinkStatus) -> some View {
        let state: LocalizedStringResource = link.isShared ? "clientRecord.link.shared" : "clientRecord.link.created"
        let waiting = LocalizedStringResource("clientRecord.timeline.link.noAnswer").resolved(in: locale)
        return row(icon: document.kind.icon, title: Text(verbatim: link.formTitle), words: link.formTitle) {
            Text(spoken: "\(state.resolved(in: locale)) · \(waiting)", locale: locale)
        } badges: {
            EmptyView()
        }
    }

    private func formRow(_ form: HealthForm) -> some View {
        row(icon: document.kind.icon, title: Text("clientRecord.documents.healthForm")) {
            Text(spoken: formDetail(form), locale: locale)
        } badges: {
            if isNew { StatusChip(label: "clientRecord.timeline.toSee", style: StatusPalette.pending) }
            if form.signedAt != nil {
                StatusChip(label: "health.consent.status.signed", style: StatusPalette.confirmed)
            } else {
                StatusChip(label: "health.consent.status.notSigned", style: StatusPalette.pending)
            }
        }
        .accessibilityHint(Text("clientRecord.documents.healthForm.openHint"))
    }

    private func answerRow(_ answer: ClientFormAnswerLine) -> some View {
        let version = FormLinkWords.version(answer.version, locale: locale)
        return row(icon: document.kind.icon, title: Text(verbatim: answer.formTitle), words: answer.formTitle) {
            Text(spoken: "\(formatters.shortDate(answer.at)) · \(version)", locale: locale)
        } badges: {
            if answer.isReviewed {
                StatusChip(label: "clientRecord.timeline.reviewed", style: StatusPalette.completed)
            } else {
                StatusChip(label: "clientRecord.timeline.toReview", style: StatusPalette.pending)
            }
        }
    }

    private func formDetail(_ form: HealthForm) -> String {
        let who: LocalizedStringResource = form.filledBy == .client
            ? "clientRecord.documents.healthForm.byClient" : "clientRecord.documents.healthForm.byYou"
        guard let signedAt = form.signedAt else { return who.resolved(in: locale) }
        return "\(formatters.shortDate(signedAt)) · \(who.resolved(in: locale))"
    }

    // MARK: - Row

    private func row(
        icon: Icon, title: Text, words: String? = nil, @ViewBuilder details: () -> some View,
        @ViewBuilder badges: () -> some View
    ) -> some View {
        Button(action: onOpen) {
            ListRowContent(title: title, titleWords: words, accessories: [.chevron]) {
                IconTile(icon: icon, area: .forms)
            } details: {
                details()
            } badges: {
                badges()
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }
}
