//
//  CustomFormQuestion.swift
//  BelloHub
//

import Foundation

/// One question of one of her forms. The `id` stays the same across versions (editing the words keeps it), so two
/// versions can be compared on the questions they share (`FormScoring.sharedQuestionIDs`).
struct CustomFormQuestion: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    /// The sentence the client reads; for a section its heading, for a signature the words she signs.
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
    /// Only for `section`: its level (form import fidelity, C1).
    var section: FormSectionHeading?
    /// Only for `text`: a long text, a date, a phone or an e-mail (C3). Nil is one line of text.
    var input: FormTextInput?
    /// Only for a choice: the client may add a few words after her choice ("Details:", C3).
    var asksDetails: Bool
    /// A block of her document for her own notes ("For office use", C6): kept in her form, never published to the
    /// client, and filled by her in the answer's review.
    var isForProfessional: Bool

    init(id: UUID = UUID(), text: String, kind: FormQuestionKind, isRequired: Bool = true,
         options: [FormOption] = [], photo: FormPhotoRequest? = nil, file: FormFileRequest? = nil,
         section: FormSectionHeading? = nil, input: FormTextInput? = nil, asksDetails: Bool = false,
         isForProfessional: Bool = false) {
        self.id = id
        self.text = text
        self.kind = kind
        self.isRequired = isRequired
        self.options = options
        self.photo = photo
        self.file = file
        self.section = section
        self.input = input
        self.asksDetails = asksDetails
        self.isForProfessional = isForProfessional
    }

    private enum CodingKeys: String, CodingKey {
        case id, text, kind, isRequired, options, photo, file, section, input, asksDetails, isForProfessional
    }

    /// Reads every question stored before form import fidelity: no section, input, details or professional flag.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        text = try container.decode(String.self, forKey: .text)
        kind = try container.decode(FormQuestionKind.self, forKey: .kind)
        isRequired = try container.decode(Bool.self, forKey: .isRequired)
        options = try container.decode([FormOption].self, forKey: .options)
        photo = try container.decodeIfPresent(FormPhotoRequest.self, forKey: .photo)
        file = try container.decodeIfPresent(FormFileRequest.self, forKey: .file)
        section = try container.decodeIfPresent(FormSectionHeading.self, forKey: .section)
        input = try container.decodeIfPresent(FormTextInput.self, forKey: .input)
        asksDetails = try container.decodeIfPresent(Bool.self, forKey: .asksDetails) ?? false
        isForProfessional = try container.decodeIfPresent(Bool.self, forKey: .isForProfessional) ?? false
    }

    /// A question with none of the new fields is stored exactly as before, so an older copy reads the same record.
    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(text, forKey: .text)
        try container.encode(kind, forKey: .kind)
        try container.encode(isRequired, forKey: .isRequired)
        try container.encode(options, forKey: .options)
        try container.encodeIfPresent(photo, forKey: .photo)
        try container.encodeIfPresent(file, forKey: .file)
        try container.encodeIfPresent(section, forKey: .section)
        try container.encodeIfPresent(input, forKey: .input)
        if asksDetails { try container.encode(asksDetails, forKey: .asksDetails) }
        if isForProfessional { try container.encode(isForProfessional, forKey: .isForProfessional) }
    }

    func option(_ optionID: UUID) -> FormOption? {
        options.first { $0.id == optionID }
    }

    /// Something the client answers on the link: not a heading and not one of her own fields.
    var isAskedOfClient: Bool { kind.isQuestion && !isForProfessional }
}
