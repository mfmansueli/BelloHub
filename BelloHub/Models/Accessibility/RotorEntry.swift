//
//  RotorEntry.swift
//  BelloHub
//

import Foundation

/// One stop of a custom VoiceOver rotor ("Appointments", "Free hours", "Waiting for you"): the identity of the
/// element it moves to and the words the rotor says for it. The screens build their entries with pure builders in
/// `Support/` (`CalendarRotorEntries`, `HomeRotorEntries`, `AlertsRotorEntries`), so the order and the words are
/// tested without VoiceOver; the view only marks each element with `rotorStop(_:)` under the same id.
struct RotorEntry: Identifiable, Hashable, Sendable {
    /// The id the element carries (`rotorStop(_:)`): a visit's uuid, an hour row's anchor, an alert card's identifier.
    let id: String
    /// What the rotor reads for this stop, already joined by `SpokenLabel` ("10:00, Camila Rocha, Glow Facial").
    let label: String
}
