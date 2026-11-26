//
//  AuditedElement.swift
//  BelloHubUITests
//

import XCTest

/// What the audit rules read of one accessibility element, copied once from an `XCUIElement` or from a snapshot so
/// the rules (`AuditIssueFilter`, `LabelSweep`) are plain functions that can be tested without launching the app.
struct AuditedElement: Equatable {
    /// `UIAccessibilityTraits.header`.
    static let headerTrait: UInt64 = 1 << 16

    var identifier: String = ""
    var label: String = ""
    var type: XCUIElement.ElementType = .other
    var frame: CGRect = .zero
    var isEnabled = true
    /// The accessibility traits, when the snapshot exposes them (`nil`: unknown, never "no traits").
    var traits: UInt64?
    /// The labels of the static texts drawn inside the element (a button whose children the system exposes).
    var childTexts: [String] = []
    /// Inside the tab bar or the status bar: drawn and sized by the system.
    var isInSystemBar = false
    /// A navigation-bar item or a segment of a segmented control: the system draws the capsule smaller than the area
    /// that answers (a 36 pt glass item, a 32 pt segment), so the reach check leaves them to the hit-region audit.
    var isSystemSized = false

    var isHeader: Bool {
        traits.map { $0 & Self.headerTrait != 0 } ?? false
    }

    /// Something she taps: the element types the reach rule measures.
    var isControl: Bool {
        Self.controlTypes.contains(type)
    }

    /// The name used in a report: the identifier when there is one, else the label.
    var name: String {
        identifier.isEmpty ? label : identifier
    }

    static let controlTypes: Set<XCUIElement.ElementType> = [
        .button, .link, .switch, .toggle, .textField, .secureTextField, .searchField, .textView, .slider, .stepper,
        .menuButton, .popUpButton
    ]
}

extension AuditedElement {
    /// Copies an element the audit reported. Reading it is a round trip to the app, so it is done once per issue.
    @MainActor
    init(element: XCUIElement) {
        self.init(
            identifier: element.identifier, label: element.label, type: element.elementType, frame: element.frame,
            isEnabled: element.isEnabled
        )
    }

    /// Copies one node of a snapshot. Its traits are read through the snapshot object's `traits` property, which
    /// XCTest has but does not publish (the same one Appium's WebDriverAgent reads); when a later Xcode drops it the
    /// header check reports that it could not run instead of failing every screen.
    @MainActor
    init(snapshot: XCUIElementSnapshot, isInSystemBar: Bool, isSystemSized: Bool = false) {
        let object = snapshot as AnyObject
        var traits: UInt64?
        if object.responds(to: NSSelectorFromString("traits")) {
            traits = (object.value(forKey: "traits") as? NSNumber)?.uint64Value
        }
        let texts = snapshot.children.filter { $0.elementType == .staticText }.map(\.label).filter { !$0.isEmpty }
        self.init(
            identifier: snapshot.identifier, label: snapshot.label, type: snapshot.elementType,
            frame: snapshot.frame, isEnabled: snapshot.isEnabled, traits: traits, childTexts: texts,
            isInSystemBar: isInSystemBar, isSystemSized: isSystemSized
        )
    }
}
