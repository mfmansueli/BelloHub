//
//  RequestOutcomeAnnouncement.swift
//  BelloHub
//

import Foundation

/// What VoiceOver hears when her answer to a request reached the server (TS-04, I01, I04, I08, I09). The screen already
/// shows the outcome (the notice and the next steps), so it is an announcement, not a pill. Pure: only her own answer
/// (the request was on its way, `sending`) is announced, and the e-mail is named only when the client gave one.
enum RequestOutcomeAnnouncement: Equatable, Sendable {
    case approved(emailed: Bool)
    case declined(emailed: Bool)
    case moved(emailed: Bool)

    enum Request: Sendable {
        case booking
        case reschedule
    }

    /// The line for the change from `old` to `new`, or nil when it was not her answer landing. A suggested time
    /// also declines a booking request: its own sheet says what happened, so nothing more is said.
    static func line(
        from old: InboxRequestPhase, to new: InboxRequestPhase, request: Request, clientHasEmail: Bool,
        suggested: Bool = false
    ) -> RequestOutcomeAnnouncement? {
        guard old == .sending else { return nil }
        switch (new, request) {
        case (.accepted, .booking): return .approved(emailed: clientHasEmail)
        case (.accepted, .reschedule): return .moved(emailed: clientHasEmail)
        case (.declined, _): return suggested ? nil : .declined(emailed: clientHasEmail)
        default: return nil
        }
    }

    var text: String {
        switch self {
        case .approved(true):
            String(interface: LocalizedStringResource(
                "toast.inbox.approved.emailed", defaultValue: "Approved · the client gets an email"
            ))
        case .approved(false):
            String(interface: LocalizedStringResource("toast.inbox.approved", defaultValue: "Request approved"))
        case .declined(true):
            String(interface: LocalizedStringResource(
                "toast.inbox.declined.emailed", defaultValue: "Declined · the client gets an email"
            ))
        case .declined(false):
            String(interface: LocalizedStringResource("toast.inbox.declined", defaultValue: "Request declined"))
        case .moved(true):
            String(interface: LocalizedStringResource(
                "toast.inbox.moved.emailed", defaultValue: "Visit moved · the client gets an email"
            ))
        case .moved(false):
            String(interface: LocalizedStringResource("toast.inbox.moved", defaultValue: "Visit moved"))
        }
    }
}
