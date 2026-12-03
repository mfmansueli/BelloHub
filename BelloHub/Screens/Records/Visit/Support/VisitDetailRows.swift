//
//  VisitDetailRows.swift
//  BelloHub
//

import Foundation

/// The answers of a visit's record as rows, in the three groups of its page (10V): what was done, the result and the
/// reaction, and the aftercare and what comes next. Only what she wrote makes a row. Pure.
struct VisitDetailRows {
    struct Row: Identifiable, Equatable {
        let id: String
        let label: String
        let value: String
        var isPrivate = false
        /// A reaction she noted takes the attention color.
        var isAttention = false
        /// The `RecordCorrection.fieldKey` of this row.
        var fieldKey: String { id == "products" ? RecordCorrectableField.productsUsed.rawValue : id }
    }

    let done: [Row]
    let result: [Row]
    let next: [Row]

    var isEmpty: Bool { done.isEmpty && result.isEmpty && next.isEmpty }

    init(_ values: RecordCurrentValues, entries: [RecordFieldEntry], formatters: Formatters) {
        let locale = formatters.locale
        func standard(_ field: RecordCorrectableField, isPrivate: Bool = false) -> Row? {
            guard let value = values.value(field), !value.isEmpty else { return nil }
            return Row(
                id: field.rawValue, label: field.title.resolved(in: locale), value: value, isPrivate: isPrivate
            )
        }
        let products = values.products
        done = [
            standard(.technique),
            products.isEmpty ? nil : Row(
                id: "products", label: RecordCorrectableField.productsUsed.title.resolved(in: locale),
                value: formatters.list(products)
            )
        ].compactMap { $0 } + entries.map { entry in
            Row(
                id: "field.\(entry.key)", label: entry.name,
                value: RecordEntryText.text(entry, formatters: formatters, locale: locale)
            )
        } + [standard(.notes, isPrivate: true)].compactMap { $0 }
        let howItWent = values.record.result
        result = [
            howItWent == .notRecorded ? nil : Row(
                id: "result", label: LocalizedStringResource("treatmentFlow.result.title").resolved(in: locale),
                value: howItWent.title.resolved(in: locale), isAttention: howItWent == .reaction
            ),
            standard(.resultDetail), standard(.reaction)
        ].compactMap { $0 }
        next = [standard(.aftercare), standard(.nextSessionSuggestion), standard(.nextVisitReminder, isPrivate: true)]
            .compactMap { $0 }
    }
}
