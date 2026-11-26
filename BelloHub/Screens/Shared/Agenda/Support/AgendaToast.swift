//
//  AgendaToast.swift
//  BelloHub
//

import Foundation

/// The words of the toasts the agenda raises (Calendar, Appointment and its sheets, Visits to close): one owner per
/// message, so a view model and its tests read the same text (docs/plans/toasts.md section 2.1, rows W02 to W33).
///
/// Privacy (D76): no client name, service, time or price; the screen the toast lands on already shows who and when.
enum AgendaToast {
    // MARK: - Calendar

    /// W02: she tapped a blocked band that was removed meanwhile (another device, a sync).
    static var blockGone: String {
        String(interface: LocalizedStringResource(
            "toast.calendar.blockGone", defaultValue: "This time isn't blocked anymore"
        ))
    }

    // MARK: - Closing a visit

    /// W13, W48: the chip and the undo link show it; VoiceOver hears it.
    static var markedCompleted: String {
        String(interface: LocalizedStringResource("toast.visit.markedCompleted", defaultValue: "Marked completed"))
    }

    /// W22, W33: the sheet closed or the card left, so the pill says it, with Undo.
    static var visitCompleted: String {
        String(interface: LocalizedStringResource("toast.visit.completed", defaultValue: "Visit completed"))
    }

    /// W15, and the toast's Undo of W22 and W33: the visit holds its time again.
    static var reopened: String {
        String(interface: LocalizedStringResource("toast.visit.reopened", defaultValue: "Reopened"))
    }

    /// W15: undoing her cancel of a link visit restores the booking, and the server e-mails the client.
    static var reopenedClientTold: String {
        String(interface: LocalizedStringResource(
            "toast.visit.reopenedSent", defaultValue: "Reopened · the client gets an email"
        ))
    }

    /// W15: the undo link was tapped after its window (replaces the alert).
    static var undoTooLate: String {
        String(interface: LocalizedStringResource(
            "toast.visit.undoTooLate", defaultValue: "This can only be undone right after the change"
        ))
    }

    /// A change on the visit could not be saved: nothing was changed.
    static var changeFailed: String {
        String(interface: LocalizedStringResource(
            "toast.visit.changeFailed", defaultValue: "Couldn't save that change"
        ))
    }

    // MARK: - Appointment

    /// W16.
    static var markedConfirmed: String {
        String(interface: LocalizedStringResource("toast.visit.markedConfirmed", defaultValue: "Marked as confirmed"))
    }

    /// W17.
    static var markedSent: String {
        String(interface: LocalizedStringResource("toast.visit.markedSent", defaultValue: "Marked as sent"))
    }

    /// W18: the notice that the booking site refused her move goes away.
    static var keptTime: String {
        String(interface: LocalizedStringResource("toast.visit.keptTime", defaultValue: "Kept at the current time"))
    }

    /// W21: the Edit appointment sheet saved and closed.
    static var saved: String {
        String(interface: LocalizedStringResource("toast.visit.saved", defaultValue: "Saved"))
    }

    /// W21: a new service on a link visit reaches the booking site, which e-mails the client.
    static var savedClientTold: String {
        String(interface: LocalizedStringResource(
            "toast.visit.savedSent", defaultValue: "Saved · the client gets an email"
        ))
    }

    // MARK: - Booking page (W19)

    /// The retry for a visit made by hand is under way.
    static var pageAdding: String {
        String(interface: LocalizedStringResource(
            "toast.visit.pageAdding", defaultValue: "Adding it to your booking page…"
        ))
    }

    static var pageAdded: String {
        String(interface: LocalizedStringResource("toast.visit.pageAdded", defaultValue: "On your booking page"))
    }

    static var pageWaiting: String {
        String(interface: LocalizedStringResource(
            "toast.visit.pageWaiting", defaultValue: "It goes out when you're online"
        ))
    }

    static var pageFailed: String {
        String(interface: LocalizedStringResource(
            "toast.visit.pageFailed", defaultValue: "Couldn't add it to your booking page"
        ))
    }

    // MARK: - Chats

    /// W05, W08, W29, W32: WhatsApp or Messages opened with the text ready; the screen says it in place, so this is
    /// said to VoiceOver only.
    static var chatOpened: String {
        String(interface: LocalizedStringResource("toast.visit.chatOpened", defaultValue: "Chat opened"))
    }

    /// W05, W08, W32: the chat could not open (the client or the text is gone).
    static var chatFailed: String {
        String(interface: LocalizedStringResource("toast.visit.chatFailed", defaultValue: "Couldn't open the chat"))
    }

    // MARK: - No-show history

    /// W26.
    static var forgiven: String {
        String(interface: LocalizedStringResource("toast.noShow.forgiven", defaultValue: "Forgiven"))
    }

    /// W27.
    static var countReset: String {
        String(interface: LocalizedStringResource("toast.noShow.countReset", defaultValue: "Count starts again"))
    }

    /// W27: the vault could not be reached, so nothing changed.
    static var countResetFailed: String {
        String(interface: LocalizedStringResource(
            "toast.noShow.countResetFailed", defaultValue: "Couldn't start the count again"
        ))
    }

    /// W28: online booking goes by phone number, and the client has none.
    static var needsPhone: String {
        String(interface: LocalizedStringResource("toast.noShow.needsPhone", defaultValue: "Add a phone number first"))
    }

    // MARK: - Treatment plan

    /// W30.
    static var planSaved: String {
        String(interface: LocalizedStringResource("toast.plan.saved", defaultValue: "Plan saved"))
    }

    /// W30.
    static var planSaveFailed: String {
        String(interface: LocalizedStringResource("toast.plan.saveFailed", defaultValue: "Couldn't save the plan"))
    }

    /// W31.
    static var planFinished: String {
        String(interface: LocalizedStringResource("toast.plan.finished", defaultValue: "Plan finished"))
    }

    /// W31.
    static var planStopped: String {
        String(interface: LocalizedStringResource("toast.plan.stopped", defaultValue: "Plan stopped"))
    }

    /// W31.
    static var planResumed: String {
        String(interface: LocalizedStringResource("toast.plan.resumed", defaultValue: "Plan resumed"))
    }
}
