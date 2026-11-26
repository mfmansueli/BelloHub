//
//  ToastAction.swift
//  BelloHub
//

import Foundation

/// The one button a toast may carry (docs/plans/toasts.md section 1.8). The titles are a closed list so every toast
/// in the app offers the same few words. A toast button is never the only way to do what it offers (WCAG 2.2.1): every
/// Undo has a lasting path and every Try again repeats a control that is still on screen.
struct ToastAction {
    enum Title: String, CaseIterable, Identifiable, Sendable {
        /// Only where the inverse exists, the client has not been told, and it runs at once (toasts.md section 3).
        case undo
        /// Only where repeating is safe.
        case tryAgain
        /// Go to the thing just made (the moved visit, the new profile).
        case open
        /// A system permission she has to turn on.
        case settings

        var id: String { rawValue }

        var label: LocalizedStringResource {
            switch self {
            case .undo: LocalizedStringResource("toast.action.undo", defaultValue: "Undo")
            case .tryAgain: LocalizedStringResource("toast.action.tryAgain", defaultValue: "Try again")
            case .open: LocalizedStringResource("toast.action.open", defaultValue: "Open")
            case .settings: LocalizedStringResource("toast.action.settings", defaultValue: "Settings")
            }
        }

        /// The title in the interface language, for the pill and the announcement.
        func text(in locale: Locale = InterfaceLocale.current) -> String {
            label.resolved(in: locale)
        }
    }

    let title: Title
    /// Runs on the main actor when she taps the button; the toast goes away with it.
    let perform: @MainActor () -> Void

    init(_ title: Title, perform: @escaping @MainActor () -> Void) {
        self.title = title
        self.perform = perform
    }
}
