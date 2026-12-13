//
//  DocumentDetailFacts.swift
//  BelloHub
//

import SwiftUI

/// What a kept paper, file or patch test says, as rows, and for a patch test with a reaction the live line (CV-DO6).
/// Its own view so the component snapshot draws it without the sheet's NavigationStack and PDF view, which the
/// renderer cannot flatten (the unit test host stopped on it).
struct DocumentDetailFacts: View {
    let detail: DocumentDetail
    let formatters: Formatters

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private struct Row {
        let label: LocalizedStringResource
        let value: String

        var key: String { label.key }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            ListCard(dividerInset: Spacing.md) {
                ForEach(rows, id: \.key) { row in
                    LabeledValueRow(label: Text(row.label)) { value(row.value) }
                }
            }
            if case .patchTest(let test) = detail, test.result == .reaction {
                LiveResultLine(text: Text(patchLive(test)), identifier: "documentDetail.live")
            }
        }
    }

    /// A value can be one long word (de "Behandlungseinwilligung" is wider than the line at AX3): there, where every
    /// row stacks, it takes the largest size in which that word fits whole. Below those sizes it is a plain text: the
    /// fitted title's ideal width is its widest word, so beside the label it broke one word per line (CV-DO5).
    @ViewBuilder
    private func value(_ text: String) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            WordFitTitle(text: text, fonts: [Typography.body], isHeader: false)
        } else {
            Text(verbatim: text).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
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
}
