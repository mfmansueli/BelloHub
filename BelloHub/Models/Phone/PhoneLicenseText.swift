//
//  PhoneLicenseText.swift
//  BelloHub
//

import Foundation

/// The license text of the phone rules as paragraphs: the file's lines are cut at 80 characters, which would break a
/// second time on a narrow screen or at a large text size. Pure.
enum PhoneLicenseText {
    static func paragraphs(of text: String) -> [String] {
        var paragraphs: [String] = []
        var lines: [String] = []
        func close() {
            if !lines.isEmpty { paragraphs.append(lines.joined(separator: " ")) }
            lines = []
        }
        for line in text.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.allSatisfy({ $0 == "-" }) {
                close()
            } else {
                lines.append(trimmed)
            }
        }
        close()
        return paragraphs
    }
}
