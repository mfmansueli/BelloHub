//
//  View+AnnouncesScreen.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// Posts VoiceOver's "screen changed" with the step's title when it appears, so the focus moves to the new step and its
/// result is heard at once (docs/plans/toasts.md 1.16: the `SuccessSeal` result steps announce themselves instead of a
/// toast, since a pill on top would repeat them). SwiftUI's `AccessibilityNotification` has no screen-changed case, so
/// the UIKit notification is posted; without VoiceOver it does nothing.
private struct ScreenAnnouncement: ViewModifier {
    let title: LocalizedStringResource
    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content.onAppear {
            UIAccessibility.post(notification: .screenChanged, argument: title.resolved(in: locale))
        }
    }
}

extension View {
    /// A result step: VoiceOver hears `title` as the screen changes to it.
    func announcesScreen(_ title: LocalizedStringResource) -> some View {
        modifier(ScreenAnnouncement(title: title))
    }
}
