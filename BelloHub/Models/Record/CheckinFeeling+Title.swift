//
//  CheckinFeeling+Title.swift
//  BelloHub
//

import Foundation

extension CheckinFeeling {
    /// The option the client tapped, in the check-in page's own words (JOURNEY-12): their words, never a stronger one.
    /// As the record and the reaction note keep it: a past fact. The talk answer says what she asked, never a skin
    /// problem ("Wanted to talk to you", D281, D312).
    var title: LocalizedStringResource {
        switch self {
        case .reaction:
            LocalizedStringResource("checkin.reaction.past", defaultValue: "Wanted to talk to you")
        case .good, .okay, .irritated: cardTitle
        }
    }

    /// The same words on the Alerts card, while it waits for her: the talk answer is said from her side, with the
    /// page's verb, in the present (D281).
    var cardTitle: LocalizedStringResource {
        switch self {
        case .good: LocalizedStringResource("alerts.mailbox.checkin.good", defaultValue: "Skin: “Great”")
        case .okay: LocalizedStringResource("alerts.mailbox.checkin.okay", defaultValue: "Skin: “All normal”")
        case .irritated:
            LocalizedStringResource("alerts.mailbox.checkin.irritated", defaultValue: "Skin: “A bit irritated”")
        case .reaction: LocalizedStringResource("alerts.mailbox.checkin.reaction", defaultValue: "Wants to talk to you")
        }
    }

    /// D281, D312: "I want to talk to {name}" needs her, and the one next step is the client's chat; a reaction note
    /// or a check visit would read it as a skin problem. "A bit irritated" keeps both.
    var asksToTalk: Bool { self == .reaction }
}
