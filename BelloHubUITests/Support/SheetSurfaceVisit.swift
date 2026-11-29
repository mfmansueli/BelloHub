//
//  SheetSurfaceVisit.swift
//  BelloHubUITests
//

import XCTest

/// One screen `SheetSurfaceAuditUITests` looks at: how to reach it, and what shows once it is open.
struct SheetSurfaceVisit {
    let name: String
    let kind: PresentationKind
    var arguments: [String] = ["-uiSeed", "onboarded"]
    /// Content that is meant to reach the edges (a photo on black), so the edges are not read.
    var reachesEdges = false
    let ready: String
    let open: @MainActor (XCUIApplication) -> Void
}
