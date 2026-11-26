//
//  AuditSnapshot.swift
//  BelloHubUITests
//

import XCTest

/// The elements of a screen, read in one round trip (`XCUIElement.snapshot()`) instead of one query per element.
enum AuditSnapshot {
    /// Drawn and sized by the system: their content is marked `isInSystemBar`.
    private static let systemBars: Set<XCUIElement.ElementType> = [.navigationBar, .tabBar, .toolbar, .statusBar]

    /// Every element of the tree except the keyboard's, flattened.
    @MainActor
    static func elements(of root: XCUIElementSnapshot) -> [AuditedElement] {
        var found: [AuditedElement] = []
        collect(root, inSystemBar: false, into: &found)
        return found
    }

    @MainActor
    private static func collect(_ node: XCUIElementSnapshot, inSystemBar: Bool, into found: inout [AuditedElement]) {
        if node.elementType == .keyboard { return }
        let inBar = inSystemBar || systemBars.contains(node.elementType)
        found.append(AuditedElement(snapshot: node, isInSystemBar: inBar))
        for child in node.children { collect(child, inSystemBar: inBar, into: &found) }
    }
}
