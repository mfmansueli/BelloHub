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
        /// A row of the card of ways to start (the empty Clients list, canvas Cv-B "CL-02"): an icon tile, the title,
        /// a line under it and, for the quickest way, a badge. The card sits above the buttons.
        case choice
        /// The way back from a page that failed to load ("Try again", CV-RE4, FD-72): the neutral glass as a small
        /// capsule sized to its words, centered under the line, so the failure does not read as the screen's task.
        case retry
    }

    enum Kind {
        case perform(() -> Void)
        /// The system share sheet with this text (the Clients tab's "Share your booking link").
        case share(String)
    }

    let level: Level
    let title: Text
    var icon: Icon?
    let identifier: String
    var isLoading = false
    let kind: Kind
    /// A choice row's line under the title, its tile's area and its badge ("Fastest").
    var subtitle: Text?
    var area: IconTile.Area = .rest
    var badge: Text?

    var id: String { identifier }

    /// The card of choices (in the host's order: the canvas puts the quickest first), the glass buttons (every
    /// primary, then every secondary) and the tertiary ones under them, each level in the host's order: a host that
    /// lists Import before Add still gets Add on top.
    static func arranged(_ actions: [EmptyStateAction]) -> Arrangement {
        Arrangement(
            choices: actions.filter { $0.level == .choice },
            glass: actions.filter { $0.level == .primary } + actions.filter { $0.level == .secondary },
            retry: actions.filter { $0.level == .retry },
            tertiary: actions.filter { $0.level == .tertiary }
        )
    }

    /// Where each action goes in the state, top to bottom.
    struct Arrangement {
        let choices: [EmptyStateAction]
        let glass: [EmptyStateAction]
        /// Under the glass buttons, each a capsule sized to its words.
        let retry: [EmptyStateAction]
        let tertiary: [EmptyStateAction]
    }

    static func primary(
        _ title: Text, icon: Icon? = nil, id: String, isLoading: Bool = false, action: @escaping () -> Void
    ) -> EmptyStateAction {
        EmptyStateAction(
            level: .primary, title: title, icon: icon, identifier: id, isLoading: isLoading, kind: .perform(action)
        )
    }

    /// "Try again" on a page that could not load (CV-RE4): one small capsule under the words.
    static func retry(
        _ title: Text, id: String, isLoading: Bool = false, action: @escaping () -> Void
    ) -> EmptyStateAction {
        EmptyStateAction(level: .retry, title: title, identifier: id, isLoading: isLoading, kind: .perform(action))
    }

    static func secondary(
        _ title: Text, icon: Icon? = nil, id: String, action: @escaping () -> Void
    ) -> EmptyStateAction {
        EmptyStateAction(level: .secondary, title: title, icon: icon, identifier: id, kind: .perform(action))
    }

    static func tertiary(
        _ title: Text, icon: Icon? = nil, id: String, action: @escaping () -> Void
    ) -> EmptyStateAction {
        EmptyStateAction(level: .tertiary, title: title, icon: icon, identifier: id, kind: .perform(action))
    }

    /// A row of the card of ways to start; `share` makes it open the system share sheet with that text.
    static func choice(
        _ title: Text, subtitle: Text, icon: Icon, area: IconTile.Area, badge: Text? = nil, id: String,
        share: String? = nil, action: @escaping () -> Void = {}
    ) -> EmptyStateAction {
        EmptyStateAction(
            level: .choice, title: title, icon: icon, identifier: id,
            kind: share.map { .share($0) } ?? .perform(action), subtitle: subtitle, area: area, badge: badge
        )
    }

    /// A tertiary action that shares `text` through the system sheet.
    static func share(_ title: Text, text: String, id: String) -> EmptyStateAction {
        EmptyStateAction(level: .tertiary, title: title, icon: .share, identifier: id, kind: .share(text))
    }
}
