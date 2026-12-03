//
//  PhoneParseAnswer.swift
//  BelloHub
//

/// The engine's answer to `parse`, as it writes it: one object, with an `ok` that says which of the two it is.
enum PhoneParseAnswer: Decodable {
    case number(PhoneNumberValue)
    case refused(PhoneParseFailure)

    private enum CodingKeys: CodingKey {
        case ok
    }

    init(from decoder: any Decoder) throws {
        self = try decoder.container(keyedBy: CodingKeys.self).decode(Bool.self, forKey: .ok)
            ? .number(PhoneNumberValue(from: decoder))
            : .refused(PhoneParseFailure(from: decoder))
    }
}
