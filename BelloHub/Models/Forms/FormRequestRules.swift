//
//  FormRequestRules.swift
//  BelloHub
//

import Foundation

/// The rules of photo and file requests (D188, C1 to C4), with no IO: their limits, the request a question of each kind
/// carries, and how many items a form asks for. The server (`contracts/forms.ts`) and the page (`customForm.ts`) hold
/// the same numbers; change them together.
enum FormRequestRules {
    // MARK: - Limits

    /// Form import fidelity (C4): an anamnesis asks for front, left and right plus optional regions; was 1...4.
    static let photoCounts = 1...6
    static let fileCounts = 1...3
    /// Photos and files one form may ask for in all: each is its own envelope, so this caps what one link can send.
    /// Was 10 (C4: current photos, optional regions and photos from before).
    static let maxItemsPerForm = 20
    /// What each photo of a request shows ("Front"), as on the server (`REQUEST.photoLabelChars`).
    static let maxPhotoLabelCharacters = 60
    /// How to take the photos (D199): the length of a question, as on the server (`REQUEST.photoDetailsChars`).
    static let maxPhotoDetailsCharacters = 240
    /// A file the client sends: a PDF or a photo, like a paper she keeps (`ConsentDocument`).
    static let maxFileBytes = ConsentDocument.maximumBytes
    /// A photo after the page shrank it (at most 2048 px on its long side, web `REQUEST_PHOTO_SIDE`). A 2048 px JPEG is
    /// well below it; anything above was not made by the page. The app files it through its own photo pipeline
    /// (`ImageIOPhotoProcessing.maximumSide`), so what it keeps is never larger whatever the page sent.
    static let maxPhotoBytes = 3 * 1_024 * 1_024
    static let photoContentType = "image/jpeg"
    /// What the page accepts as a file (MIME types, as they travel in the sealed payload).
    static let fileContentTypes: Set<String> = ["application/pdf", "image/jpeg", "image/png", "image/heic"]

    // MARK: - Requests

    /// The question with the request its kind needs and no other: a photo request gets one (purpose Before, one
    /// photo, tips on) when it has none, a file request likewise; every other kind carries neither. Counts are kept
    /// within their range.
    static func normalized(_ question: CustomFormQuestion) -> CustomFormQuestion {
        var updated = question
        switch question.kind {
        case .photoRequest:
            var photo = question.photo ?? FormPhotoRequest()
            photo.count = clamped(photo.count, to: photoCounts)
            photo.labels = cleanedLabels(photo.labels, count: photo.count)
            updated.photo = photo
            updated.file = nil
            updated.options = []
            updated.section = nil
        case .fileRequest:
            var file = question.file ?? FormFileRequest()
            file.count = clamped(file.count, to: fileCounts)
            updated.file = file
            updated.photo = nil
            updated.options = []
            updated.section = nil
        case .section:
            updated.photo = nil
            updated.file = nil
            updated.options = []
            updated.section = question.section ?? FormSectionHeading()
        case .text, .number, .singleChoice, .multipleChoice, .yesNo, .signature:
            updated.photo = nil
            updated.file = nil
            updated.section = nil
        }
        return updated
    }

    /// The labels of a photo request as they are kept and published: trimmed, cut to the cap, blank ones dropped, at
    /// most one per photo; nil when none is left.
    static func cleanedLabels(_ labels: [String]?, count: Int) -> [String]? {
        let kept = (labels ?? [])
            .map { String($0.trimmingCharacters(in: .whitespacesAndNewlines).prefix(maxPhotoLabelCharacters)) }
            .filter { !$0.isEmpty }
            .prefix(count)
        return kept.isEmpty ? nil : Array(kept)
    }

    /// How to take the photos as it is kept and published (D199): trimmed, cut to the cap, nil when nothing is left.
    /// The cap counts UTF-16 units, as the server does, and never splits a character.
    static func cleanedDetails(_ details: String?) -> String? {
        let trimmed = (details ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        var kept = ""
        for character in trimmed {
            guard kept.utf16.count + character.utf16.count <= maxPhotoDetailsCharacters else { break }
            kept.append(character)
        }
        return kept.isEmpty ? nil : kept
    }

    /// How many photos or files a question asks for; zero for a question answered with words or choices.
    static func itemCount(of question: CustomFormQuestion) -> Int {
        switch question.kind {
        case .photoRequest: clamped(question.photo?.count ?? 1, to: photoCounts)
        case .fileRequest: clamped(question.file?.count ?? 1, to: fileCounts)
        case .text, .number, .singleChoice, .multipleChoice, .yesNo, .section, .signature: 0
        }
    }

    static func itemCount(of questions: [CustomFormQuestion]) -> Int {
        questions.reduce(0) { $0 + itemCount(of: $1) }
    }

    /// Whether the form asks for anything sent as a photo or a file, so the page shows the authorization box.
    static func asksForItems(_ questions: [CustomFormQuestion]) -> Bool {
        questions.contains { $0.kind.isRequest }
    }

    /// Whether one more request of `count` items still fits in the form.
    static func canAdd(_ count: Int, to questions: [CustomFormQuestion]) -> Bool {
        itemCount(of: questions) + count <= maxItemsPerForm
    }

    static func clamped(_ count: Int, to range: ClosedRange<Int>) -> Int {
        min(max(count, range.lowerBound), range.upperBound)
    }
}
