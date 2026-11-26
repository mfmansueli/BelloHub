//
//  AuditOptions.swift
//  BelloHubUITests
//

import Foundation

/// How one audited screen is checked beyond the Xcode audit: its exceptions, its reach size and which sweeps run.
struct AuditOptions {
    var exceptions = AuditExceptions()
    /// The smallest side of a control on this screen.
    var reach: ReachSize = .standard
    /// Families of controls with their own size (`["calendar.visit.": .grid]`).
    var reachByPrefix: [String: ReachSize] = [:]
    /// The label sweep, the reach check and the header check (off for a screen that is mostly the system's).
    var sweeps = true
    /// A screen that is a part of another (a lower half, an open menu) does not need its own heading.
    var needsHeader = true

    func reach(for element: AuditedElement) -> ReachSize {
        reachByPrefix.first { element.identifier.hasPrefix($0.key) }?.value ?? reach
    }
}
