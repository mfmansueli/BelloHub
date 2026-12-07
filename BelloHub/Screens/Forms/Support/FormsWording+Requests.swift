//
//  FormsWording+Requests.swift
//  BelloHub
//

import Foundation

/// The words of photo and file requests in the builder (D188, canvas formularios-fotos item 1).
extension FormsWording {
    /// "Photos · Before · 3 photos · required" or "Files · up to 2 files · optional": the line under a request.
    static func requestSummary(_ question: CustomFormQuestion, locale: Locale) -> String {
        let count = FormRequestRules.itemCount(of: question)
        var parts = [kind(question.kind).resolved(in: locale)]
        switch question.kind {
        case .photoRequest:
            parts.append((question.photo?.purpose ?? .before).title.resolved(in: locale))
            parts.append(photoCount(count).resolved(in: locale))
        case .fileRequest:
            parts.append(fileCount(count).resolved(in: locale))
        case .text, .number, .singleChoice, .multipleChoice, .yesNo, .section, .signature:
            break
        }
        let need = question.isRequired
            ? LocalizedStringResource("formBuilder.question.requiredPart")
            : LocalizedStringResource("formPreview.optional")
        parts.append(need.resolved(in: locale))
        return parts.joined(separator: " · ")
    }

    /// The issues of the whole form that the builder says in a notice over it (the title and the questions say theirs
    /// in place): too many questions, too many photos and files, a consent with no words or too many. Nil for the rest.
    static func formIssue(_ issue: FormIssue) -> LocalizedStringResource? {
        switch issue {
        case .tooManyQuestions: LocalizedStringResource("formBuilder.issue.tooManyQuestions")
        case .tooManyItems: LocalizedStringResource("formBuilder.issue.tooManyItems")
        case .tooManySections: LocalizedStringResource("formBuilder.issue.tooManySections")
        case .tooManySignatures: LocalizedStringResource("formBuilder.issue.tooManySignatures")
        case .tooLarge: LocalizedStringResource("formBuilder.issue.tooLarge")
        case .noConsentText: LocalizedStringResource("formBuilder.issue.noConsentText")
        case .consentTooLong: LocalizedStringResource("formBuilder.issue.consentTooLong")
        case .noTitle, .noQuestions, .noIndicator, .question, .indicator: nil
        }
    }

    /// "3 photos".
    static func photoCount(_ count: Int) -> LocalizedStringResource {
        LocalizedStringResource("formRequest.photoCount", defaultValue: "\(count) photos")
    }

    /// "Up to 2 files": the client may send fewer.
    static func fileCount(_ count: Int) -> LocalizedStringResource {
        LocalizedStringResource("formRequest.fileCount", defaultValue: "up to \(count) files")
    }
}
