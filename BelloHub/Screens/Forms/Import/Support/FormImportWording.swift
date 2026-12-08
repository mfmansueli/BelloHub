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
        case .needsInternet: LocalizedStringResource("formImport.error.needsInternet")
        case .unsupportedType: LocalizedStringResource("formImport.error.unsupported")
        case .tooLarge: LocalizedStringResource("formImport.error.tooLarge")
        case .noText: LocalizedStringResource("formImport.error.noText")
        case .wordUnreadable: LocalizedStringResource("formImport.error.word")
        case .cancelled: LocalizedStringResource("formImport.error.cancelled")
        }
    }

    /// What the bar over the button says (C10): the page being read, then the questions being put in order, then
    /// the share Apple Intelligence has checked.
    static func progress(_ progress: FormImportProgress) -> LocalizedStringResource {
        switch progress.stage {
        case .reading:
            LocalizedStringResource(
                "formImport.progress.reading",
                defaultValue: "Reading page \(progress.currentPage) of \(progress.total)"
            )
        case .building: LocalizedStringResource("formImport.progress.building")
        case .resolving: LocalizedStringResource("formImport.progress.resolving")
        }
    }

    /// Why a question is marked "Check this" (C7).
    static func reviewReason(_ review: FormImportReview) -> LocalizedStringResource {
        switch review {
        case .choiceKind: LocalizedStringResource("formImport.review.reason.choiceKind")
        case .alreadyKnown: LocalizedStringResource("formImport.review.reason.alreadyKnown")
        case .diagram: LocalizedStringResource("formImport.review.reason.diagram")
        case .tooLong: LocalizedStringResource("formImport.review.reason.tooLong")
        case .unclear: LocalizedStringResource("formImport.review.reason.unclear")
        }
    }

    /// The review's summary (C7): "9 sections · 2 photo requests · signature · 5 to check", only what it has.
    static func summary(_ summary: FormImportSummary, locale: Locale) -> String {
        var parts: [LocalizedStringResource] = []
        if summary.sections > 0 {
            parts.append(LocalizedStringResource(
                "formImport.summary.sections", defaultValue: "\(summary.sections) sections"
            ))
        }
        if summary.photoRequests > 0 {
            parts.append(LocalizedStringResource(
                "formImport.summary.photos", defaultValue: "\(summary.photoRequests) photo requests"
            ))
        }
        if summary.hasSignature { parts.append(LocalizedStringResource("formImport.summary.signature")) }
        if summary.toCheck > 0 {
            parts.append(LocalizedStringResource(
                "formImport.summary.toCheck", defaultValue: "\(summary.toCheck) to check"
            ))
        }
        return parts.map { $0.resolved(in: locale) }.joined(separator: " · ")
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
