//
//  Toast.swift
//  BelloHub
//

import Foundation

/// One toast: a pill's words, its kind, its result and at most one button. The id is the pill's: a working toast
/// keeps it when its result takes its place, so the pill does not leave and come back.
///
/// Privacy (D76, toasts.md section 1.10): the message never names a client and never carries anything from a record;
/// the only arguments a `toast.*` key may take are counts (`ToastStringsTests`).
struct Toast: Identifiable {
    let id: UUID
    var message: String
    var kind: ToastKind
    /// The result it reports, which sets the haptic; nil while it is working.
    var feedback: FeedbackKind?
    var action: ToastAction?

    init(
        id: UUID = UUID(), message: String, kind: ToastKind, feedback: FeedbackKind? = nil, action: ToastAction? = nil
    ) {
        self.id = id
        self.message = message
        self.kind = kind
        self.feedback = feedback ?? FeedbackKind.natural(for: kind)
        self.action = action
    }

    /// What VoiceOver says: the words, then the button's title ("Archived, Undo").
    func announcement(in locale: Locale = InterfaceLocale.current) -> String {
        guard let action else { return message }
        let title = action.title.text(in: locale)
        return LocalizedStringResource("toastAnnouncement.withAction", defaultValue: "\(message), \(title)")
            .resolved(in: locale)
    }

    /// Two toasts say the same thing when their words, kind and button title match; a repeat only restarts the time.
    func saysTheSame(as other: Toast) -> Bool {
        message == other.message && kind == other.kind && action?.title == other.action?.title
    }
}
