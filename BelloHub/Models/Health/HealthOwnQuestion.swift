//
//  HealthOwnQuestion.swift
//  BelloHub
//

import Foundation

/// A question she wrote herself for her health form (D188, canvas 12.2 "Add my own question"), asked after the catalog
/// questions. Her words are the same in every booking language: she wrote them once, in hers. Stored with the template
/// in the clear, like which catalog questions she asks: her questions are not a client's data (forms-contract.md); the
/// client's answers are sealed like every other health answer, under `key`.
struct HealthOwnQuestion: Identifiable, Hashable, Codable, Sendable {
    /// Every own question's key starts with this, so it can never meet a catalog key.
    static let keyPrefix = "own."

    /// "own." and a UUID: stable across versions, so an answer still finds its question after she rewords it.
    let key: String
    /// The sentence the client reads, in her words.
    var prompt: String
    /// Yes or no, choices or text: the three ways the catalog questions are answered too.
    var kind: HealthQuestionKind
    /// Her choices of a `choices` question, in her order. Empty for the other kinds.
    var options: [HealthOption]
    /// "Required" (12.2): the booking page does not send the form until the client answers it (the page already reads
    /// `required` on an intake question). Off unless she turns it on, and not stored while off, so the versions
    /// stored before the switch keep their shape and read as not required.
    var isRequired: Bool
    /// "If yes, ask for details" (12.2, D198): a yes opens a text field on the booking page, and what the client writes
    /// there comes back with her yes (`HealthForm.details`). Yes or no questions only; not stored while off, like
    /// `isRequired`.
    var asksDetails: Bool

    var id: String { key }

    init(key: String = HealthOwnQuestion.makeKey(), prompt: String, kind: HealthQuestionKind,
         options: [HealthOption] = [], isRequired: Bool = false, asksDetails: Bool = false) {
        self.key = key
        self.prompt = prompt
        self.kind = kind
        self.options = kind == .choices ? options : []
        self.isRequired = isRequired
        self.asksDetails = kind == .yesNo && asksDetails
    }

    private enum CodingKeys: String, CodingKey {
        case key, prompt, kind, options, isRequired, asksDetails
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        key = try container.decode(String.self, forKey: .key)
        prompt = try container.decode(String.self, forKey: .prompt)
        kind = try container.decode(HealthQuestionKind.self, forKey: .kind)
        options = try container.decode([HealthOption].self, forKey: .options)
        isRequired = try container.decodeIfPresent(Bool.self, forKey: .isRequired) ?? false
        asksDetails = try container.decodeIfPresent(Bool.self, forKey: .asksDetails) ?? false
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(key, forKey: .key)
        try container.encode(prompt, forKey: .prompt)
        try container.encode(kind, forKey: .kind)
        try container.encode(options, forKey: .options)
        if isRequired { try container.encode(true, forKey: .isRequired) }
        if asksDetails { try container.encode(true, forKey: .asksDetails) }
    }

    static func makeKey(_ id: UUID = UUID()) -> String {
        keyPrefix + id.uuidString.lowercased()
    }

    static func isOwnKey(_ key: String) -> Bool {
        key.hasPrefix(keyPrefix)
    }

    /// The question as the catalog shapes one, so the answer list, the booking page and the review read it like any
    /// other: her sentence is both its name and its prompt, it is for every profession and it is on.
    var asQuestion: HealthQuestion {
        HealthQuestion(
            key: key, name: prompt, prompt: prompt, kind: kind, options: options, allowsNone: false,
            professions: [], isOnByDefault: true
        )
    }
}
