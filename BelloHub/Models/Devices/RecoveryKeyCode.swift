//
//  RecoveryKeyCode.swift
//  BelloHub
//

import CryptoKit
import Foundation

/// The recovery key (D340): her vault seed itself, written as a password AutoFill can save and suggest. The seed and
/// one check byte in Crockford base32, in groups of four: `7KQ2-M9XD-…` (28 characters, 7 groups). The check byte
/// catches a key from another app or a typo before anything is tried. Pure; the seed never leaves this type as text
/// except for the Passwords save.
enum RecoveryKeyCode {
    private static let alphabet = Array("0123456789ABCDEFGHJKMNPQRSTVWXYZ")
    private static let groupSize = 4
    /// The seed and its check byte, in base32 characters.
    static let characterCount = ((KeyDerivation.entropyLength + 1) * 8 + 4) / 5
    /// With the dashes between groups.
    static var encodedLength: Int { characterCount + (characterCount - 1) / groupSize }

    static func encode(_ seed: Data) -> String {
        precondition(seed.count == KeyDerivation.entropyLength, "the recovery key is the seed")
        let characters = base32(seed + [check(seed)])
        return stride(from: 0, to: characters.count, by: groupSize).map { start in
            String(characters[start..<min(start + groupSize, characters.count)])
        }.joined(separator: "-")
    }

    /// The seed, or nil when the text is not a recovery key (wrong length, a character outside the alphabet, the check
    /// byte off). Spaces and dashes are ignored, letters may be lower case, and O, I and L read as 0, 1 and 1.
    static func decode(_ text: String) -> Data? {
        // SEC-29: a value far longer than a key is refused before it is looked at.
        guard text.utf8.count <= encodedLength * 2 else { return nil }
        let cleaned = text.uppercased().filter { $0 != "-" && !$0.isWhitespace }.map { character -> Character in
            switch character {
            case "O": "0"
            case "I", "L": "1"
            default: character
            }
        }
        guard cleaned.count == characterCount else { return nil }
        var bits = 0
        var buffer = 0
        var bytes: [UInt8] = []
        for character in cleaned {
            guard let value = alphabet.firstIndex(of: character) else { return nil }
            buffer = (buffer << 5) | value
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8((buffer >> bits) & 0xFF))
            }
        }
        guard bytes.count == KeyDerivation.entropyLength + 1 else { return nil }
        let seed = Data(bytes.prefix(KeyDerivation.entropyLength))
        guard ConstantTime.equal(Data([check(seed)]), Data([bytes[KeyDerivation.entropyLength]])) else { return nil }
        return seed
    }

    private static func check(_ seed: Data) -> UInt8 {
        Array(SHA256.hash(data: Data("BelloHub recovery key v1".utf8) + seed))[0]
    }

    private static func base32(_ data: Data) -> [Character] {
        var output: [Character] = []
        var buffer = 0
        var bits = 0
        for byte in data {
            buffer = (buffer << 8) | Int(byte)
            bits += 8
            while bits >= 5 {
                bits -= 5
                output.append(alphabet[(buffer >> bits) & 31])
            }
        }
        if bits > 0 { output.append(alphabet[(buffer << (5 - bits)) & 31]) }
        return output
    }
}
