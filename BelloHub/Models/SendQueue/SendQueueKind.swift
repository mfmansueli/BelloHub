//
//  SendQueueKind.swift
//  BelloHub
//

import Foundation

/// The messages the send queue suggests (D176, canvas fila-envio-2026-12), most urgent first: when two of one client
/// fall on the same day they become one message, and the more urgent one gives it its words. Each kind says how its
/// time is set (`Timing`), how long it can still go out (`window`), and which opened chats count as sent.
enum SendQueueKind: String, CaseIterable, Codable, Identifiable, Sendable {
    case reminder
    case noShow
    case aftercare
    case howDidItGo
    case reactionFollowUp
    case cancelled
    /// P6 (D230, A28): a form, consent or health form she sent 2 days ago that is still not answered.
    case formReminder
    /// P8 (D248, F14): the follow-up photos she planned after a visit; its row opens the chat with her form's link.
    case followUpPhotos
    case birthday
    case returnDue
    case notBack

    /// How a kind's time is set.
    enum Timing: Equatable, Sendable {
        /// The evening before, at her reminder hour (`NotificationPrefs.reminderTimeMinutes`, the e-mail's hour too).
        case reminderHour
        /// Minutes after the visit ends.
        case afterEnd
        /// Minutes after the visit starts.
        case afterStart
        /// A clock time on the kind's own day.
        case clock
    }

    /// How long a message stays sendable once due. Nil never passes: it waits, going down the list.
    enum Window: Equatable, Sendable {
        /// Until this many minutes before the visit starts.
        case beforeVisit(minutes: Int)
        /// This many days after it became due.
        case days(Int)
        /// Until the end of the day this many days after the date it is about (a birthday).
        case daysAfterDate(Int)
    }

    var id: String { rawValue }

    var priority: Int { Self.allCases.firstIndex(of: self) ?? 0 }

    var timing: Timing {
        switch self {
        case .reminder: .reminderHour
        case .aftercare: .afterEnd
        case .noShow: .afterStart
        case .howDidItGo, .reactionFollowUp, .cancelled, .formReminder, .followUpPhotos, .birthday, .returnDue,
             .notBack:
            .clock
        }
    }

    /// The minutes of `timing` when she changed nothing: 2 hours after the end, 1 hour after the start, 10:00, or
    /// 9:00 for a birthday. The reminder's hour is her reminder setting, so it has none here.
    var defaultMinutes: Int {
        switch self {
        case .reminder: 18 * 60
        case .aftercare: 120
        case .noShow: 60
        case .birthday: 9 * 60
        case .howDidItGo, .reactionFollowUp, .cancelled, .formReminder, .followUpPhotos, .returnDue, .notBack: 10 * 60
        }
    }

    /// Canvas "Quando passa a hora": a reminder until 2 hours before the visit, aftercare 2 days, how did it go, the
    /// rebooking offers and a form's reminder 3 days (never past the link's own end), a birthday until 2 days after
    /// it. Returns, plans, not back and reactions never pass.
    var window: Window? {
        switch self {
        case .reminder: .beforeVisit(minutes: 120)
        case .aftercare: .days(2)
        case .howDidItGo, .noShow, .cancelled, .formReminder, .followUpPhotos: .days(3)
        case .birthday: .daysAfterDate(2)
        case .reactionFollowUp, .returnDue, .notBack: nil
        }
    }

    /// What the message log keeps when the queue opens the chat: the kind, never the text.
    var logTemplate: String {
        switch self {
        case .reminder: BuiltInQuickReply.confirm.rawValue
        case .aftercare: BuiltInQuickReply.aftercare.rawValue
        case .howDidItGo: BuiltInQuickReply.checkIn.rawValue
        case .reactionFollowUp: "reactionCheckIn"
        case .noShow: "noShowRebook"
        case .cancelled: "cancelledRebook"
        case .formReminder: "formReminder"
        case .followUpPhotos: "followUpPhotos"
        case .birthday: "birthday"
        case .returnDue: "followUp"
        case .notBack: "winBack"
        }
    }

    /// The chats that count as this message sent: the queue's own, and the ones the follow-up queue already knows
    /// (`FollowUpKind.messageTemplates`, one owner), so a message sent from a visit or a record counts here too.
    var templates: Set<String> {
        var own: Set<String> = [logTemplate]
        if let followUp { own.formUnion(followUp.messageTemplates) }
        // Follow-up photos go as a form link: the chat its send sheet opens counts
        // (`FormSendViewModel.messageTemplate`).
        if opensFormLink { own.insert("formLink") }
        return own
    }

    /// The follow-up reason this kind continues, where there is one.
    var followUp: FollowUpKind? {
        switch self {
        case .reminder: .reminder
        case .returnDue: .returnDue
        case .notBack: .notBack
        case .birthday: .birthday
        case .noShow, .aftercare, .howDidItGo, .reactionFollowUp, .cancelled, .formReminder, .followUpPhotos: nil
        }
    }

    /// A kind about one visit: it reads the visit's day, time and service.
    var isAboutVisit: Bool {
        switch self {
        case .reminder, .noShow, .aftercare, .howDidItGo, .cancelled: true
        case .reactionFollowUp, .formReminder, .followUpPhotos, .birthday, .returnDue, .notBack: false
        }
    }

    /// Its row opens the client's chat with a new link of her form (`FormSendSheet`), not a message of the queue's:
    /// "Send one by one" skips it and it never merges with another message of the day.
    var opensFormLink: Bool { self == .followUpPhotos }

    /// Its name in the settings and in a merged row ("Reminder + Birthday").
    var label: LocalizedStringResource {
        switch self {
        case .reminder: LocalizedStringResource("sendQueue.kind.reminder", defaultValue: "Reminder")
        case .noShow: LocalizedStringResource("sendQueue.kind.noShow", defaultValue: "Missed visit")
        case .aftercare: LocalizedStringResource("sendQueue.kind.aftercare", defaultValue: "Aftercare")
        case .howDidItGo: LocalizedStringResource("sendQueue.kind.howDidItGo", defaultValue: "How did it go?")
        case .reactionFollowUp:
            LocalizedStringResource("sendQueue.kind.reactionFollowUp", defaultValue: "Reaction follow-up")
        case .cancelled: LocalizedStringResource("sendQueue.kind.cancelled", defaultValue: "Canceled visit")
        case .formReminder:
            LocalizedStringResource("sendQueue.kind.formReminder", defaultValue: "Reminder to answer")
        case .followUpPhotos:
            LocalizedStringResource("sendQueue.kind.followUpPhotos", defaultValue: "Follow-up photos")
        case .birthday: LocalizedStringResource("sendQueue.kind.birthday", defaultValue: "Birthday")
        case .returnDue: LocalizedStringResource("sendQueue.kind.returnDue", defaultValue: "Time to come back")
        case .notBack: LocalizedStringResource("sendQueue.kind.notBack", defaultValue: "Not back in a while")
        }
    }
}
