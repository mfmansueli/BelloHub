//
//  CheckinFeeling+Title.swift
//  BelloHub
//

import Foundation

extension CheckinFeeling {
    /// The option the client tapped, in the check-in page's own words (JOURNEY-12): their words, never a stronger one.
    /// The talk answer is said from her side, with the page's verb (D281).
    /// The Alerts card, the reaction note started from it and the record say it the same way.
    var title: LocalizedStringResource {
        switch self {
        case .good: LocalizedStringResource("alerts.mailbox.checkin.good", defaultValue: "Skin: “Great”")
        case .okay: LocalizedStringResource("alerts.mailbox.checkin.okay", defaultValue: "Skin: “All normal”")
        case .irritated:
            LocalizedStringResource("alerts.mailbox.checkin.irritated", defaultValue: "Skin: “A bit irritated”")
        case .reaction: LocalizedStringResource("alerts.mailbox.checkin.reaction", defaultValue: "Wants to talk to you")
        }
    }
}
