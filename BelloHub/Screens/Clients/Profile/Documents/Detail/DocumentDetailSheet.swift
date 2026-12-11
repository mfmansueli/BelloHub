//
//  DocumentDetailSheet.swift
//  BelloHub
//

import SwiftUI

/// The read-only detail of a kept paper, file or patch test (#7, #8, A23f, D305), in the client's mist (D270):
/// what it is, its facts as rows, the document itself with "Open" (the share sheet), and for a patch test with a
/// reaction the live line that says it is at the top of the record (CV-DO6). "Edit" in the corner opens its editor;
/// nothing is changed here.
struct DocumentDetailSheet: View {
    let detail: DocumentDetail
    let clientID: UUID
    let formatters: Formatters
    let onEdit: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    ListCard(dividerInset: Spacing.md) {
                        ForEach(rows, id: \.key) { row in
                            LabeledValueRow(label: Text(row.label)) { Text(verbatim: row.value) }
                        }
                    }
                    if case .patchTest(let test) = detail, test.result == .reaction {
                        LiveResultLine(text: Text(patchLive(test)), identifier: "documentDetail.live")
                    }
                    if let document = detail.document {
                        ConsentDocumentPreview(document: document)
                        ShareLink(item: SharedDocument(document: document), preview: SharePreview(title)) {
                            Label { Text("toast.action.open") } icon: { Image(icon: .share) }
                        }
                        .buttonStyle(.belloSecondary)
                        .accessibilityIdentifier("documentDetail.open")
                    }
                }
                .padding(Spacing.gutter)
            }
            .onClientMist(clientID)
            .navigationTitle(Text(verbatim: title))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("documentDetail.close")
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(action: edit) { Text("clientProfile.edit") }
                        .accessibilityIdentifier("documentDetail.edit")
                }
            }
        }
        .accessibilityIdentifier("documentDetail.\(detail.id)")
    }

    private struct Row {
        let label: LocalizedStringResource
        let value: String

        var key: String { label.key }
    }

    private var title: String {
        switch detail {
        case .paper(let record): ClientDocumentWording.title(of: .consent(record), locale: locale)
        case .file(let file): ClientDocumentWording.title(of: .file(file), locale: locale)
        case .patchTest: LocalizedStringResource("clientRecord.documents.patchTest").resolved(in: locale)
        }
    }

    private var rows: [Row] {
        switch detail {
        case .paper(let record):
            var rows = [
                Row(label: "consent.kind", value: String(localized: record.kind.title.localized(in: locale))),
                Row(label: "consentCopy.date", value: formatters.shortDate(record.effectiveDate))
            ]
            if let note = record.note, !note.isEmpty { rows.append(Row(label: "consent.note", value: note)) }
            return rows
        case .file(let file):
            var rows = [Row(label: "clientFile.date", value: formatters.shortDate(file.createdAt))]
            if let name = file.document.fileName, !name.isEmpty {
                rows.append(Row(label: "clientFile.document", value: name))
            }
            return rows
        case .patchTest(let test):
            var rows = [
                Row(label: "patch.product", value: test.product),
                Row(label: "patch.result", value: ClientDocumentWording.patchResult(test, locale: locale)),
                Row(label: "patch.date", value: formatters.shortDate(test.testedAt)),
                Row(label: "patch.hours", value: formatters.duration(minutes: test.observedHours * 60))
            ]
            if let area = test.area, !area.isEmpty { rows.insert(Row(label: "patch.areaField", value: area), at: 1) }
            if let notes = test.notes, !notes.isEmpty { rows.append(Row(label: "patch.notes", value: notes)) }
            return rows
        }
    }

    private func patchLive(_ test: PatchTest) -> LocalizedStringResource {
        let product = BidiIsolate.wrap(test.product)
        return LocalizedStringResource(
            "patch.live", defaultValue: "At the top of the record: ⚠ Patch test reaction: \(product)"
        )
    }

    /// The editor opens once this sheet is gone, so the two never stack.
    private func edit() {
        dismiss()
        onEdit()
    }
}
