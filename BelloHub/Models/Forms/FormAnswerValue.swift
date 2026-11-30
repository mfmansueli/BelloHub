//
//  FormAnswerValue.swift
//  BelloHub
//

import Foundation

/// What the client answered to one question. Option answers store option ids (stable across versions), so the same
/// answer can be read and compared on another version of the form.
enum FormAnswerValue: Hashable, Sendable {
    case text(String)
    /// The picked options: one for a single choice or yes/no, any number for a multiple choice.
    case choices([UUID])
    case number(Double)

    var choiceIDs: [UUID] {
        if case .choices(let ids) = self { return ids }
        return []
    }
}

// Coded as {"text": "…"}, {"choices": ["…"]} or {"number": 3} instead of Swift's synthesized {"text": {"_0": …}}, so
// the stored JSON stays readable by any future reader (and by a test that pins it).
extension FormAnswerValue: Codable {
    private enum CodingKeys: String, CodingKey {
        case text, choices, number
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let ids = try container.decodeIfPresent([UUID].self, forKey: .choices) {
            self = .choices(ids)
        } else if let number = try container.decodeIfPresent(Double.self, forKey: .number) {
            self = .number(number)
        } else {
            self = .text(try container.decodeIfPresent(String.self, forKey: .text) ?? "")
        }
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .text(let text): try container.encode(text, forKey: .text)
        case .choices(let ids): try container.encode(ids, forKey: .choices)
        case .number(let number): try container.encode(number, forKey: .number)
        }
    }
}
