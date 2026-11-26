//
//  SettingsToastText.swift
//  BelloHub
//

import Foundation

/// The toast words every settings and catalog screen shares (docs/plans/toasts.md section 2.5, T5), so the same
/// event reads the same on Availability, Booking settings, Services or Record fields. Feature-specific words stay in
/// their view model; these are the ones two or more screens say.
enum SettingsToastText {
    /// An autosave control (a switch, a picker, a rule) could not be saved; the control went back to what is stored.
    static var saveFailed: String {
        String(interface: LocalizedStringResource(
            "toast.settings.saveFailed", defaultValue: "Couldn't save that change"
        ))
    }

    /// A field or a sheet that stays open saved what she typed.
    static var saved: String {
        String(interface: LocalizedStringResource("toast.settings.saved", defaultValue: "Saved"))
    }

    /// Her booking link is on the clipboard.
    static var linkCopied: String {
        String(interface: LocalizedStringResource("toast.settings.linkCopied", defaultValue: "Link copied"))
    }

    /// The App Store's subscriptions sheet could not open (Plan, and the Delete account step).
    static var manageSubscriptionsFailed: String {
        String(interface: LocalizedStringResource(
            "toast.plan.manageFailed", defaultValue: "Couldn't open your subscriptions"
        ))
    }

    /// A text other than the link is on the clipboard.
    static var copied: String {
        String(interface: LocalizedStringResource("toast.settings.copied", defaultValue: "Copied"))
    }
}
