//
//  DeviceRowText.swift
//  BelloHub
//

import Foundation

/// "Last used 3 weeks ago" (K16, K17), from the server's `lastSeenAt`. One owner for the list and the detail.
enum DeviceRowText {
    static func lastUsed(_ date: Date?, locale: Locale) -> String {
        guard let date else { return "" }
        let when = date.formatted(.relative(presentation: .named, unitsStyle: .wide).locale(locale))
        return LocalizedStringResource("devices.lastOpened", defaultValue: "Last used \(when)").resolved(in: locale)
    }
}
