//
//  ServiceDeletionText.swift
//  BelloHub
//

import SwiftUI

/// The message of "Delete this service?", shared by the list's swipe and the editor's button (SET-14): how many
/// visits still to come use it and how many people on her waitlist asked for it, when any do, then what stays as it
/// is. Joined as one string, so no "%@ %@" key ends up in the catalog. When the visits could not be read
/// (`upcomingUnknown`), it says so instead of reading as none (toasts.md 4.3, S59).
enum ServiceDeletionText {
    static func message(upcoming: Int, waiting: Int = 0, upcomingUnknown: Bool = false, locale: Locale) -> Text {
        var parts: [String] = []
        if upcomingUnknown {
            parts.append(String(localized: LocalizedStringResource(
                "services.delete.upcomingUnknown",
                defaultValue: "We couldn't check your booked visits. Any that use it stay booked."
            ).localized(in: locale)))
        } else if upcoming > 0 {
            parts.append(String(localized: LocalizedStringResource(
                "services.delete.upcoming", defaultValue: "\(upcoming) upcoming appointments use it and stay booked."
            ).localized(in: locale)))
        }
        if waiting > 0 {
            parts.append(String(localized: LocalizedStringResource(
                "services.delete.waitlist",
                defaultValue: "\(waiting) people on your waitlist asked for it and stay on the list."
            ).localized(in: locale)))
        }
        parts.append(String(localized: LocalizedStringResource("services.delete.message").localized(in: locale)))
        return Text(verbatim: parts.joined(separator: " "))
    }
}
