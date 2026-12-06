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
        case .text, .number, .singleChoice, .multipleChoice, .yesNo:
            break
        }
        let need = question.isRequired
            ? LocalizedStringResource("formBuilder.question.requiredPart")
            : LocalizedStringResource("formPreview.optional")
        parts.append(need.resolved(in: locale))
        return parts.joined(separator: " · ")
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
