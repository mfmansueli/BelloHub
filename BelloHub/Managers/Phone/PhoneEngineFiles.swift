//
//  PhoneEngineFiles.swift
//  BelloHub
//

import Foundation

/// The two files of the telephone engine, made by scripts/sync-phone-engine.sh.
struct PhoneEngineFiles: Sendable {
    /// The program. The file ends in .txt because Xcode may compile a .js file of a synchronized folder.
    let script: String
    /// Every country's numbering data, as JSON text.
    let data: String

    /// Nil when a file is missing or cannot be read.
    static func bundled(in bundle: Bundle = .main) -> PhoneEngineFiles? {
        guard let script = text("phone-engine.js", "txt", in: bundle),
              let data = text("phone-data", "json", in: bundle) else { return nil }
        return PhoneEngineFiles(script: script, data: data)
    }

    private static func text(_ name: String, _ type: String, in bundle: Bundle) -> String? {
        bundle.url(forResource: name, withExtension: type).flatMap { try? String(contentsOf: $0, encoding: .utf8) }
    }
}
