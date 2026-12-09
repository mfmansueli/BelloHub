//
//  ConsentTextHash.swift
//  BelloHub
//

import CryptoKit
import Foundation

/// The one rule that ties a signature to the words signed (D188, G2): the text is normalized once, when she saves it,
/// and its hash is the SHA-256 of those exact UTF-8 bytes, as 64 lowercase hex digits. The server checks a published
/// consent with the same hash of the bytes it receives (`contracts/forms.ts`), and the page echoes the hash in the
/// sealed signature, so the app knows which version's words the client saw. Never normalize again before hashing:
/// a stored text is hashed as it is.
enum ConsentTextHash {
    /// Her text as it is kept and published: every line break as "\n", Unicode in its composed form (NFC), and no
    /// blank space around the whole. Nothing inside the text changes: it is hers word for word (G1). Idempotent.
    static func normalized(_ text: String) -> String {
        text.replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .precomposedStringWithCanonicalMapping
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// SHA-256 of the text's UTF-8 bytes, lowercase hex.
    static func hash(of text: String) -> String {
        SHA256.hash(data: Data(text.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    /// D228: the hash of everything the client signs: her text, her image-use words and her document's pages. With
    /// neither image use nor pages it is the text's own hash (D188, unchanged); otherwise the text, "image-use" and her
    /// words, then "page" and each page's SHA-256 in order, joined by U+001E and hashed once. The server's
    /// `consentContentHash` (contracts/forms.ts) is the same rule.
    static func signed(text: String, imageUse: String?, pageHashes: [String]) -> String {
        var parts = [text]
        if let imageUse { parts += ["image-use", imageUse] }
        for page in pageHashes { parts += ["page", page] }
        return parts.count == 1 ? hash(of: text) : hash(of: parts.joined(separator: "\u{1E}"))
    }

    /// The short "text code" her copy prints (12.4): the hash's first eight digits, upper case, in two groups of four
    /// ("3F9A 21C7"), enough to tell versions apart at a glance; the full hash is in the record.
    static func code(of hash: String) -> String {
        let head = String(hash.prefix(8)).uppercased()
        guard head.count == 8 else { return head }
        return head.prefix(4) + " " + head.suffix(4)
    }

    /// A 64-digit lowercase hex string, the only shape a hash takes on the wire.
    static func isWellFormed(_ hash: String) -> Bool {
        hash.count == 64 && hash.allSatisfy { ("0"..."9").contains($0) || ("a"..."f").contains($0) }
    }
}
