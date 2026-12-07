//
//  FormImportWording.swift
//  BelloHub
//

import Foundation

/// The words the import screens build from what was read. One owner, so the review and its tests say the same.
enum FormImportWording {
    static func error(_ error: FormTextReadError) -> LocalizedStringResource {
        switch error {
        case .unreadable: LocalizedStringResource("formImport.error.unreadable")
        case .unsupportedType: LocalizedStringResource("formImport.error.unsupported")
        case .tooLarge: LocalizedStringResource("formImport.error.tooLarge")
        case .noText: LocalizedStringResource("formImport.error.noText")
        case .wordUnreadable: LocalizedStringResource("formImport.error.word")
        }
    }

    /// "2 pages · 14 lines read".
    static func readSummary(_ read: FormReadText, locale: Locale) -> String {
        [
            LocalizedStringResource("formImport.read.pages", defaultValue: "\(read.pageCount) pages"),
            LocalizedStringResource("formImport.read.lines", defaultValue: "\(read.lines.count) lines read")
        ].map { $0.resolved(in: locale) }.joined(separator: " · ")
    }

    /// "From line 2: “Do you have any allergies?”".
    static func fromLine(_ line: Int, source: String) -> LocalizedStringResource {
        LocalizedStringResource("formImport.health.fromLine", defaultValue: "From line \(line): “\(source)”")
    }

    /// The line under a question: its kind, and its choices when it has its own.
    static func questionDetail(_ question: CustomFormQuestion, locale: Locale) -> String {
        let kind = FormsWording.kind(question.kind).resolved(in: locale)
        guard question.kind.hasOwnOptions, !question.options.isEmpty else { return kind }
        let options = question.options.map(\.text).formatted(.list(type: .or).locale(locale))
        return kind + ": " + options
    }
}
