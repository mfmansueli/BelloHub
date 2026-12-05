//
//  AppointmentAction+Display.swift
//  BelloHub
//

import SwiftUI

/// The words and the icon of each action, one table for the pinned button, the round actions and the rows under the
/// visit.
extension AppointmentAction {
    @MainActor var title: LocalizedStringKey {
        LocalizedStringKey(fullTitle.key)
    }

    @MainActor private var fullTitle: LocalizedStringResource {
        Self.titles[self] ?? "appointment.action.message"
    }

    /// What VoiceOver adds to a round action: the whole title, when the word under the circle is another one.
    @MainActor
    func roundHint(in locale: Locale) -> String? {
        let full = fullTitle.resolved(in: locale)
        return full == roundTitle.resolved(in: locale) ? nil : full
    }

    /// One or two words for under a round action; the whole title where there is no shorter one.
    var roundTitle: LocalizedStringResource {
        switch self {
        case .registerVisit: "clientRecord.action.register"
        case .continueRecord: "forms.draft.continue"
        case .openRecord: "visitForm.saved.openShort"
        case .runningLate: "home.action.late"
        case .bookAgain: "clientRecord.action.book"
        case .reschedule: "appointment.action.reschedule"
        case .complete: "appointment.action.complete"
        default: "appointment.action.message"
        }
    }

    var icon: Icon {
        Self.icons[self] ?? .chat
    }

    /// The area its row's tile shows (D158): what it opens, the record, a message or the agenda.
    var area: IconTile.Area {
        switch self {
        case .registerVisit, .continueRecord, .openRecord: .clients
        case .message, .runningLate: .messages
        default: .agenda
        }
    }

    /// The row opens a sheet or a screen; the others act at once.
    var opensSomething: Bool {
        switch self {
        case .complete, .undoComplete, .undoNoShow, .undoCancel: false
        default: true
        }
    }

    /// No-show and Cancel open a sheet that confirms a destructive step.
    var isDestructive: Bool {
        self == .noShow || self == .cancel
    }

    // Tables rather than switches, so adding an action stays one line each (SwiftLint's complexity limit).
    @MainActor private static let titles: [AppointmentAction: LocalizedStringResource] = [
        .complete: "appointment.action.complete", .message: "appointment.action.message",
        .runningLate: "appointment.action.runningLate", .reschedule: "appointment.action.reschedule",
        .noShow: "appointment.action.noShow", .cancel: "appointment.action.cancel",
        .registerVisit: "clientRecord.register", .continueRecord: "visitDetail.draft.continue",
        .openRecord: "visitForm.saved.open", .bookAgain: "appointment.action.bookAgain",
        .undoComplete: "appointment.action.undoComplete", .undoNoShow: "appointment.action.undoNoShow",
        .undoCancel: "appointment.action.undoCancel"
    ]

    private static let icons: [AppointmentAction: Icon] = [
        .complete: .check, .message: .chat, .runningLate: .clock, .reschedule: .calendar, .noShow: .noShow,
        .cancel: .close, .registerVisit: .register, .continueRecord: .register, .openRecord: .document,
        .bookAgain: .calendar, .undoComplete: .history, .undoNoShow: .history, .undoCancel: .history
    ]
}
