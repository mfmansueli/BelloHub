//
//  RecordFieldEntry+Writing.swift
//  BelloHub
//

import Foundation

extension [RecordFieldEntry] {
    /// The list with `entry` written for its field, in the field's place. An empty answer removes it.
    func writing(_ entry: RecordFieldEntry) -> [RecordFieldEntry] {
        var result = filter { $0.key != entry.key }
        guard !entry.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return result }
        let index = firstIndex { $0.key == entry.key } ?? result.count
        result.insert(entry, at: Swift.min(index, result.count))
        return result
    }
}
