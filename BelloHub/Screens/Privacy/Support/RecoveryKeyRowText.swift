//
//  RecoveryKeyRowText.swift
//  BelloHub
//

import Foundation

/// The recovery key row's detail (K15, K16): "Saved to Passwords on 8 December", or "Not saved". One owner for both
/// screens.
enum RecoveryKeyRowText {
    static func detail(savedAt: Date?, locale: Locale) -> String {
        guard let savedAt else { return LocalizedStringResource("recoveryKey.row.notSaved").resolved(in: locale) }
        let day = savedAt.formatted(.dateTime.day().month(.wide).locale(locale))
        return LocalizedStringResource("recoveryKey.row.saved", defaultValue: "Saved to Passwords on \(day)")
            .resolved(in: locale)
    }
}
