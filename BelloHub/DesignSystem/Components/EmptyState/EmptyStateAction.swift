//
//  EmptyStateAction.swift
//  BelloHub
//

import SwiftUI

/// One button of an `EmptyState`. The state draws and lays out its buttons itself, so every empty state in the app
/// has the same widths, order and gaps: a host only says what each button is, never how it looks or where it sits
/// (the Clients tab once had its Import button outside the state, wider than the state's own Add).
struct EmptyStateAction: Identifiable {
    /// The button level (BTN-1). The state shows its glass levels first (primary, then secondary), each at the full
    /// content width, and the text-only tertiary actions under them.
    enum Level {
        case primary
        case secondary
        case tertiary
    }

    enum Kind {
        case perform(@MainActor () -> Void)
        /// The system share sheet with this link (the Clients tab's "Share your booking link").
        case share(URL)
    }

    let level: Level
    let title: Text
    var icon: Icon?
    let identifier: String
    var isLoading = false
    let kind: Kind

    var id: String { identifier }

    /// The glass buttons (every primary, then every secondary) and the tertiary ones under them, each level in the
    /// host's order: a host that lists Import before Add still gets Add on top.
    static func arranged(_ actions: [EmptyStateAction]) -> (glass: [EmptyStateAction], tertiary: [EmptyStateAction]) {
        let glass = actions.filter { $0.level == .primary } + actions.filter { $0.level == .secondary }
        return (glass, actions.filter { $0.level == .tertiary })
    }

    static func primary(
        _ title: Text, icon: Icon? = nil, id: String, isLoading: Bool = false, action: @escaping @MainActor () -> Void
    ) -> EmptyStateAction {
        EmptyStateAction(
            level: .primary, title: title, icon: icon, identifier: id, isLoading: isLoading, kind: .perform(action)
        )
    }

    static func secondary(
        _ title: Text, icon: Icon? = nil, id: String, action: @escaping @MainActor () -> Void
    ) -> EmptyStateAction {
        EmptyStateAction(level: .secondary, title: title, icon: icon, identifier: id, kind: .perform(action))
    }

    static func tertiary(
        _ title: Text, icon: Icon? = nil, id: String, action: @escaping @MainActor () -> Void
    ) -> EmptyStateAction {
        EmptyStateAction(level: .tertiary, title: title, icon: icon, identifier: id, kind: .perform(action))
    }

    /// A tertiary action that shares `url` through the system sheet.
    static func share(_ title: Text, url: URL, id: String) -> EmptyStateAction {
        EmptyStateAction(level: .tertiary, title: title, icon: .share, identifier: id, kind: .share(url))
    }
}
