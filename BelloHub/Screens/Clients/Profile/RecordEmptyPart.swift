//
//  RecordEmptyPart.swift
//  BelloHub
//

import SwiftUI

/// Whether the section on screen has nothing in it: an empty part sits on the mist, also for a client with a photo
/// (D161 E1).
struct RecordEmptyPart: PreferenceKey {
    static let defaultValue = false

    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

extension View {
    /// On the empty state of a section of the record.
    func emptyRecordPart() -> some View {
        preference(key: RecordEmptyPart.self, value: true)
    }
}
