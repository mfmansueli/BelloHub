//
//  AlertsToastLine.swift
//  BelloHub
//

import Foundation

/// The words of the Alerts tab's toasts (TS-04, docs/plans/toasts.md section 2.12). One owner for which line answers
/// which card, so the view model never spells them. No line names the client or says anything the item carried
/// (section 1.10).
enum AlertsToastLine: Equatable, Sendable {
    /// "Mark all as seen" (I18).
    case allSeen
    /// A check-in marked handled (I19).
    case handled
    case handleFailed
    /// A check-in kept in the record, then handled (FT-10).
    case kept
    /// A data request marked handled: it moves to Privacy's answered list (I28).
    case answered
    /// An item that does not open, or a form that matched nobody, set aside (I23).
    case removed
    case removeFailed
    /// A health form put into the record she chose (I22).
    case attached
    /// The item she chose a client for was gone (I21).
    case attachFailed

    /// The pair for the card she resolved: what it says now, and what it says if the server refuses for good.
    static func resolved(_ item: MailboxAlerts.Item) -> (done: AlertsToastLine, failed: AlertsToastLine) {
        switch item {
        case .checkin: (.handled, .handleFailed)
        case .dataRequest: (.answered, .handleFailed)
        case .unopened, .unmatched: (.removed, .removeFailed)
        }
    }

    var text: String {
        String(interface: resource)
    }

    private var resource: LocalizedStringResource {
        switch self {
        case .allSeen: LocalizedStringResource("toast.alerts.allSeen", defaultValue: "All marked as seen")
        case .handled: LocalizedStringResource("toast.alerts.handled", defaultValue: "Marked as handled")
        case .handleFailed:
            LocalizedStringResource("toast.alerts.handleFailed", defaultValue: "Couldn't mark it as handled")
        case .kept: LocalizedStringResource("toast.alerts.kept", defaultValue: "Kept in the record")
        case .answered: LocalizedStringResource("toast.alerts.answered", defaultValue: "Moved to answered requests")
        case .removed: LocalizedStringResource("toast.alerts.removed", defaultValue: "Removed")
        case .removeFailed: LocalizedStringResource("toast.alerts.removeFailed", defaultValue: "Couldn't remove it")
        case .attached: LocalizedStringResource("toast.alerts.attached", defaultValue: "Added to the record")
        case .attachFailed:
            LocalizedStringResource("toast.alerts.attachFailed", defaultValue: "Couldn't add it to the record")
        }
    }
}
