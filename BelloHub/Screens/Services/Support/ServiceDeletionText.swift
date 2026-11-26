//
//  ServiceDeletionText.swift
//  BelloHub
//

import SwiftUI

/// The message of "Delete this service?", shared by the list's swipe and the editor's button (SET-14): how many
/// visits still to come use it, when any do, then what stays as it is. Joined as one string, so no "%@ %@" key ends up
/// in the catalog.
enum ServiceDeletionText {
    static func message(upcoming: Int, locale: Locale) -> Text {
        let stays = String(localized: LocalizedStringResource("services.delete.message").localized(in: locale))
        guard upcoming > 0 else { return Text(verbatim: stays) }
        let count = String(localized: LocalizedStringResource(
            "services.delete.upcoming", defaultValue: "\(upcoming) upcoming appointments use it and stay booked."
        ).localized(in: locale))
        return Text(verbatim: count + " " + stays)
    }
}
