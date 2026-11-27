//
//  AuditSnapshot.swift
//  BelloHubUITests
//

import XCTest

/// The elements of a screen, read in one round trip (`XCUIElement.snapshot()`) instead of one query per element.
enum AuditSnapshot {
    /// Drawn and sized by the system: their content is marked `isInSystemBar` and left out of the reach check.
    private static let systemBars: Set<XCUIElement.ElementType> = [.tabBar, .statusBar]
    /// The system draws these and decides where they answer (`AuditedElement.isSystemSized`): bar items and segments
    /// answer in more than the capsule drawn (a toolbar item is a 36 pt glass capsule); a switch is 63 x 28 and a
    /// stepper's halves 47 x 32 by design; a field or a compact date or time picker fills one line of its row, and
    /// the row's spacing keeps the next target away (WCAG 2.5.8). The hit-region audit still measures them all, and
    /// the label rules still read them.
    private static let systemSized: Set<XCUIElement.ElementType> = [
        .navigationBar, .segmentedControl, .switch, .toggle, .datePicker, .textField, .secureTextField, .searchField,
        .textView, .stepper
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
