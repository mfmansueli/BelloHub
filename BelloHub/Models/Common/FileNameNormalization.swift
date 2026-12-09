//
//  FileNameNormalization.swift
//  BelloHub
//

import Foundation

/// The other ways the same file name can be written in Unicode. An accent can be one character ("á", NFC) or a letter
/// and a combining accent ("a" + "\u{301}", NFD): equal for Swift, different bytes for the file system.
///
/// Why: the owner's forms were named on a Mac (NFD, "formula\u{301}rio"); on his iPhone, with his iCloud full, the
/// copies waiting to upload were stored under the NFC name, while the file importer handed back the NFD path. Every
/// read of that path was refused (POSIX 1) and only the NFC bytes opened (measured on his iPhone, 2026-12-09).
enum FileNameNormalization {
    /// The path in NFC and in NFD, leaving out any whose bytes are the path's own; empty when it has no accent.
    static func alternatives(of path: String) -> [String] {
        let own = Array(path.utf8)
        var seen: [[UInt8]] = [own]
        var found: [String] = []
        for candidate in [path.precomposedStringWithCanonicalMapping, path.decomposedStringWithCanonicalMapping] {
            let bytes = Array(candidate.utf8)
            guard !seen.contains(bytes) else { continue }
            seen.append(bytes)
            found.append(candidate)
        }
        return found
    }
}
