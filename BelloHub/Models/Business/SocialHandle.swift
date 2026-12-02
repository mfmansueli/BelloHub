//
//  SocialHandle.swift
//  BelloHub
//

import Foundation

/// Her @ on social media, as her profile keeps it and a post shows it (D143o): one leading @, no spaces, the characters
/// and the length the networks take. The one owner of the rule. Pure.
enum SocialHandle {
    /// Instagram and YouTube: 30. The others take fewer.
    static let maxLength = 30

    enum Issue: Equatable, Sendable {
        case characters
        case tooLong
    }

    /// "name", "@name" and "@ na me" are all "@name"; nil when there is nothing, or nothing a network would take.
    static func normalized(_ text: String) -> String? {
        let name = name(in: text)
        return name.isEmpty || issue(text) != nil ? nil : "@\(name)"
    }

    /// What is wrong with what she typed; the field is optional, so empty (or a lone @) is fine.
    static func issue(_ text: String) -> Issue? {
        let name = name(in: text)
        guard !name.isEmpty else { return nil }
        guard name.allSatisfy(isAllowed), name.contains(where: isLetterOrDigit) else { return .characters }
        return name.count > maxLength ? .tooLong : nil
    }

    // MARK: - Private

    private static func name(in text: String) -> String {
        String(BidiIsolate.strip(text).filter { !$0.isWhitespace }.drop { $0 == "@" || $0 == "＠" })
    }

    private static func isAllowed(_ character: Character) -> Bool {
        isLetterOrDigit(character) || character == "." || character == "_" || character == "-"
    }

    /// Letters of any script: some networks take them. A keycap emoji is a digit to Unicode: only the plain ten count.
    private static func isLetterOrDigit(_ character: Character) -> Bool {
        character.isLetter || (character.isASCII && character.isNumber)
    }
}
