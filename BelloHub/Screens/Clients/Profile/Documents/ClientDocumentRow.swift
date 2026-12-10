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
                             toReview: ConsentReviewRules.needsReview(consent), action: onOpen)
        case .patchTest(let test):
            PatchTestRow(patchTest: test, formatters: formatters, identifier: identifier,
                         action: onOpen)
        case .file(let file):
            ClientFileRow(file: file, formatters: formatters, identifier: identifier, action: onOpen)
        }
    }

    private var identifier: String { "clientRecord.documents.\(document.id)" }

    // MARK: - Kinds

    /// P6 (A23a): "Sent yesterday · opened today, 9:12" under the title; only an expired link has a chip in "Waiting".
    /// A tap opens the link's own screen, where Send again (or another way) is.
    private func linkRow(_ link: ClientFormLinkStatus) -> some View {
        let now = Date()
        let status = FormLinkStatusRules.status(of: link.link, answerIsNew: nil, now: now)
        let line = FormLinkLine.line(of: link.link, formatters: formatters, now: now, locale: locale) ?? ""
        return row(icon: document.kind.icon, title: Text(verbatim: link.formTitle), words: link.formTitle) {
            Text(spoken: line, locale: locale)
        } badges: {
            if let status, FormLinkStatusRules.showsChip(status, in: .waiting) { FormLinkStatusChip(status: status) }
        }
    }

    private func formRow(_ form: HealthForm) -> some View {
        row(icon: document.kind.icon, title: Text("clientRecord.documents.healthForm")) {
            Text(spoken: formDetail(form), locale: locale)
        } badges: {
            if isNew { FormLinkStatusChip(status: .toReview) }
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
            // Kept answers have no chip (A23a): their place in "Kept" says it.
            if !answer.isReviewed { FormLinkStatusChip(status: .toReview) }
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
