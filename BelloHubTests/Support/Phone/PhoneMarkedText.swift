//
//  PhoneMarkedText.swift
//  BelloHubTests
//

import Foundation

/// A text of an editing fixture: one bar is the caret, two bars are a selection. Positions are UTF-16 units.
struct PhoneMarkedText: Equatable {
    let text: String
    let start: Int
    let end: Int

    init(text: String, start: Int, end: Int) {
        self.text = text
        self.start = start
        self.end = end
    }

    init(_ marked: String) {
        let parts = marked.components(separatedBy: "|")
        text = parts.joined()
        start = parts[0].utf16.count
        end = parts.count > 2 ? start + parts[1].utf16.count : start
    }
}
