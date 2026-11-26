//
//  AuditSnapshot.swift
//  BelloHubUITests
//

import XCTest

/// The elements of a screen, read in one round trip (`XCUIElement.snapshot()`) instead of one query per element.
enum AuditSnapshot {
    /// Drawn and sized by the system: their content is marked `isInSystemBar`. The navigation bar is not one of them:
    /// its toolbar items are the app's buttons, sized by the app (`clients.addButton` answered in 36 pt at AX5).
    private static let systemBars: Set<XCUIElement.ElementType> = [.tabBar, .statusBar]
    /// Their buttons answer in more than the capsule the system draws (`AuditedElement.isSystemSized`).
    private static let systemSized: Set<XCUIElement.ElementType> = [.navigationBar, .segmentedControl]

    /// Every element of the tree except the keyboard's, flattened.
    @MainActor
    static func elements(of root: XCUIElementSnapshot) -> [AuditedElement] {
        var found: [AuditedElement] = []
        collect(root, inSystemBar: false, systemSized: false, into: &found)
        return found
    }

    @MainActor
    private static func collect(
        _ node: XCUIElementSnapshot, inSystemBar: Bool, systemSized: Bool, into found: inout [AuditedElement]
    ) {
        if node.elementType == .keyboard { return }
        let inBar = inSystemBar || systemBars.contains(node.elementType)
        let sized = systemSized || Self.systemSized.contains(node.elementType)
        found.append(AuditedElement(snapshot: node, isInSystemBar: inBar, isSystemSized: sized))
        for child in node.children { collect(child, inSystemBar: inBar, systemSized: sized, into: &found) }
    }
}
