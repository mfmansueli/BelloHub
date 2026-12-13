//
//  BookingReadinessScroll.swift
//  BelloHub
//

import Foundation

/// The scroll target of Go online and "See what's missing" (D261): the "On your page" group. Outside the generic
/// section, so the screen can name it without its content type.
enum BookingReadinessScroll {
    static let id = "bookingSettings.requirementsSection"

    /// "1 item missing to go online": the warning line, and what VoiceOver hears after a Go online.
    static func missingLine(_ count: Int) -> LocalizedStringResource {
        LocalizedStringResource("bookingSettings.missingLine", defaultValue: "\(count) items missing to go online")
    }
}
