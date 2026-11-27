//
//  ClientFormFeedback.swift
//  BelloHub
//

import Foundation

/// The toasts of the client form and its rows (docs/plans/toasts.md 2.4, C06 to C12): which words answer each ending,
/// and what kind of pill says them. One owner, so the edit screen, the delete row and their tests agree. Pure. Never
/// the client's name (D76): the screen she lands on already shows who it was.
enum ClientFormFeedback: CaseIterable, Equatable {
    /// An edit saved on this iPhone.
    case saved
    /// An edit saved, and her online-booking switch goes to the booking page now.
    case savedBookingPage
    /// An edit saved, and the switch waits for the network.
    case savedWaiting
    case archived
    case restored
    /// Save, Archive or Restore found a field with a problem, maybe scrolled out of view.
    case checkFields
    /// The paywall closed without a plan: the new client was not added (C06).
    case notAdded
    case tagFailed
    /// Undo of Archive could not save her back; Restore in Archived still can.
    case restoreFailed
    /// "Try again" on the booking page's side of the switch, for a client with no phone (C11).
    case needsPhone
    /// Her data left this iPhone; the server deletion was queued or there was nothing on the server (C12).
    case deleted
    /// Her data left this iPhone; the server deletion waits for the network.
    case deletedWaiting

    /// What a saved edit says. `networkWaits` is nil without a booking server (nothing goes out); a switch change goes
    /// out only when the client has a phone (`OnlineBookingSwitch`, the same rule the registration gate sends by).
    static func afterUpdate(from original: Client, to saved: Client, networkWaits: Bool?) -> ClientFormFeedback {
        guard let networkWaits, !OnlineBookingSwitch.changes(from: original, to: saved).isEmpty else { return .saved }
        return networkWaits ? .savedWaiting : .savedBookingPage
    }

    /// What a deletion says: "from this iPhone" always, because the server part is only queued (D74 wording), and the
    /// waiting form when the queue already knows the network is away.
    static func afterDeletion(serverActions: Int, networkWaits: Bool) -> ClientFormFeedback {
        serverActions > 0 && networkWaits ? .deletedWaiting : .deleted
    }

    /// The result it stands for: the pill and the haptic (`FeedbackKind`).
    var feedback: FeedbackKind {
        switch self {
        case .saved, .archived, .restored, .deleted: .saved
        case .savedBookingPage: .sent
        case .savedWaiting, .deletedWaiting: .waiting
        case .checkFields, .notAdded, .needsPhone: .needsAttention
        case .tagFailed, .restoreFailed: .failed
        }
    }

    var text: String {
        String(interface: resource)
    }

    private var resource: LocalizedStringResource {
        switch self {
        case .saved: LocalizedStringResource("toast.clients.saved", defaultValue: "Saved")
        case .savedBookingPage:
            LocalizedStringResource(
                "toast.clients.savedBookingPage", defaultValue: "Saved · updating your booking page"
            )
        case .savedWaiting:
            LocalizedStringResource(
                "toast.clients.savedWaiting", defaultValue: "Saved · it goes out when you're online"
            )
        case .archived: LocalizedStringResource("toast.clients.archived", defaultValue: "Archived")
        case .restored: LocalizedStringResource("toast.clients.restored", defaultValue: "Restored")
        case .checkFields:
            LocalizedStringResource("toast.clients.checkFields", defaultValue: "Check the fields marked in red")
        case .notAdded:
            LocalizedStringResource("toast.clients.notAdded", defaultValue: "Not added · choose a plan to add more")
        case .tagFailed: LocalizedStringResource("toast.clients.tagFailed", defaultValue: "Couldn't add this tag")
        case .restoreFailed:
            LocalizedStringResource("toast.clients.restoreFailed", defaultValue: "Couldn't restore this profile")
        case .needsPhone: LocalizedStringResource("toast.clients.needsPhone", defaultValue: "Add a phone number first")
        case .deleted:
            LocalizedStringResource("toast.clients.deleted", defaultValue: "Deleted from this iPhone and iCloud")
        case .deletedWaiting:
            LocalizedStringResource(
                "toast.clients.deletedWaiting",
                defaultValue: "Deleted here · the rest once you're online"
            )
        }
    }
}
