//
//  EditableUntilChip.swift
//  BelloHub
//

import SwiftUI

/// Until when a finalized record can still be changed, on the iPhone's clock ("Editable until 17:20 tomorrow"): a
/// record locks 24 hours after it was finalized, so the day is today or tomorrow.
struct EditableUntilChip: View {
    let lockedAt: Date
    let now: Date
    let phoneClock: Formatters
    @Environment(\.locale) private var locale

    var body: some View {
        StatusChip(text: Text(spoken: words, locale: locale), style: StatusPalette.editable)
    }

    private var words: LocalizedStringResource {
        let until = BidiIsolate.wrapLeftToRight(phoneClock.time(lockedAt))
        return phoneClock.calendar.isDate(lockedAt, inSameDayAs: now)
            ? LocalizedStringResource("record.editableUntil.today", defaultValue: "Editable until \(until) today")
            : LocalizedStringResource("visitForm.saved.editableUntil \(until)")
    }
}
