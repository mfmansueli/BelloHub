//
//  PhoneLicenses.swift
//  BelloHub
//

import Foundation

/// Reads the license text of the phone rules, which scripts/sync-phone-engine.sh puts in the app.
enum PhoneLicenses {
    /// Empty when the file cannot be read.
    static func paragraphs(in bundle: Bundle = .main) -> [String] {
        guard let url = bundle.url(forResource: "phone-licenses", withExtension: "txt"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        return PhoneLicenseText.paragraphs(of: text)
    }
}
