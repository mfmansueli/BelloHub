//
//  FormRange.swift
//  BelloHub
//

import Foundation

/// One result range of an indicator: from `start` points up to the next range's start minus one; the last range
/// is "or more". Ranges are stored by their starts only, so there can never be a gap between two of them
/// (`CustomFormRules.rangesAreValid`). Her name and her text are seen only by her, never by the client (D121).
struct FormRange: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var start: Int
    /// Her name for the range. Empty shows "Range 2" in the app. Templates bring neutral names (D122).
    var name: String
    /// Her own optional text (what she wants to remember for this range). Templates bring it empty (D122).
    var note: String

    init(id: UUID = UUID(), start: Int, name: String = "", note: String = "") {
        self.id = id
        self.start = start
        self.name = name
        self.note = note
    }
}
