//
//  CustomFormQuestion.swift
//  BelloHub
//

import Foundation

/// One question of one of her forms. The `id` stays the same across versions (editing the words keeps it), so two
/// versions can be compared on the questions they share (`FormScoring.sharedQuestionIDs`).
struct CustomFormQuestion: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    /// The sentence the client reads.
    var text: String
    var kind: FormQuestionKind
    /// "Required": the client cannot go on without answering.
    var isRequired: Bool
    /// The answers of a choice question, in the order the client sees them. Empty for text and number; the fixed
    /// yes/no pair for `yesNo` (`CustomFormRules.withKind` keeps this true).
    var options: [FormOption]
    /// Only for `photoRequest`: purpose, how many, tips (`FormRequestRules.normalized` keeps it in step with the kind).
    /// Absent in every question stored before D188, which decodes as nil.
    var photo: FormPhotoRequest?
    /// Only for `fileRequest`: how many files.
    var file: FormFileRequest?

    init(id: UUID = UUID(), text: String, kind: FormQuestionKind, isRequired: Bool = true,
         options: [FormOption] = [], photo: FormPhotoRequest? = nil, file: FormFileRequest? = nil) {
        self.id = id
        self.text = text
        self.kind = kind
        self.isRequired = isRequired
        self.options = options
        self.photo = photo
        self.file = file
    }

    func option(_ optionID: UUID) -> FormOption? {
        options.first { $0.id == optionID }
    }
}
