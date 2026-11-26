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
    /// The system draws these and decides where they answer (`AuditedElement.isSystemSized`): bar items and segments
    /// answer in more than the capsule drawn; a switch is 63 x 28 by design; a field or a compact date or time
    /// picker fills one line of its row, and the row's spacing keeps the next target away (WCAG 2.5.8). The
    /// hit-region audit still measures them all.
    private static let systemSized: Set<XCUIElement.ElementType> = [
        .navigationBar, .segmentedControl, .switch, .toggle, .datePicker, .textField, .secureTextField, .searchField,
        .textView
    ]

    /// Every element of the tree except the keyboard's, flattened.
    @MainActor
    static func elements(of root: XCUIElementSnapshot) -> [AuditedElement] {
        var found: [AuditedElement] = []
        let context = Context(window: root.frame)
        collect(root, context, into: &found)
        return found
    }

    /// What a node passes to its children.
    private struct Context {
        let window: CGRect
        var inSystemBar = false
        var systemSized = false
        var insideNamedControl = false
    }

    @MainActor
    private static func collect(_ node: XCUIElementSnapshot, _ parent: Context, into found: inout [AuditedElement]) {
        if node.elementType == .keyboard { return }
        var context = parent
        context.inSystemBar = parent.inSystemBar || systemBars.contains(node.elementType)
        context.systemSized = parent.systemSized || systemSized.contains(node.elementType)
            || LabelSweep.isSystemDrawnShape(
                node.frame, type: node.elementType, identifier: node.identifier, in: parent.window
            )
        found.append(AuditedElement(
            snapshot: node, isInSystemBar: context.inSystemBar, isSystemSized: context.systemSized,
            isInsideNamedControl: parent.insideNamedControl
        ))
        let named = AuditedElement.controlTypes.contains(node.elementType) && !node.label.isEmpty
        context.insideNamedControl = parent.insideNamedControl || named
        for child in node.children { collect(child, context, into: &found) }
    }
}
