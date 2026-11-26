//
//  LabelSweep.swift
//  BelloHubUITests
//

import XCTest

/// The rules over the spoken labels of a screen, the header check and the reach check: plain functions over
/// `AuditedElement`s, so `AccessibilityAuditRulesTests` proves each one without launching the app.
enum LabelSweep {
    static let separators: Set<Character> = ["\u{00B7}", "\u{2022}", "\u{22C5}"]
    static let isolates: ClosedRange<UInt32> = 0x2066...0x2069

    /// The label rules this element breaks.
    static func problems(of element: AuditedElement) -> [LabelRule] {
        let label = element.label
        var found: [LabelRule] = []
        if label.isEmpty {
            if element.isEnabled, Self.namedControls.contains(element.type) { found.append(.emptyLabel) }
            return found
        }
        if looksLikeIdentifier(label, identifier: element.identifier) { found.append(.identifierLike) }
        if label.contains(where: { separators.contains($0) }) { found.append(.separator) }
        if label.unicodeScalars.contains(where: { isolates.contains($0.value) }) { found.append(.isolateMarks) }
        if label.range(of: "\\b[0-9]{4}-[0-9]{2}-[0-9]{2}\\b", options: .regularExpression) != nil {
            found.append(.isoDate)
        }
        if containsEmoji(label) { found.append(.emoji) }
        if !startsWithVisibleText(element) { found.append(.visibleTextFirst) }
        return found
    }

    /// At least one heading (2.4.10 Section Headings, the headings rotor), or `nil` when no element carried traits,
    /// so the check could not run.
    static func hasHeader(_ elements: [AuditedElement]) -> Bool? {
        guard elements.contains(where: { $0.traits != nil }) else { return nil }
        return elements.contains(where: \.isHeader)
    }

    /// A control she taps that answers in less than `minimum` points on its shorter side (one point of tolerance for
    /// the hairline rounding of frames).
    static func isOutOfReach(_ element: AuditedElement, minimum: CGFloat) -> Bool {
        guard element.isControl, element.isEnabled, !element.isInSystemBar, !element.isSystemSized,
              !element.frame.isEmpty else { return false }
        return min(element.frame.width, element.frame.height) < minimum - 1
    }

    // MARK: - Rules

    private static let namedControls: Set<XCUIElement.ElementType> = [
        .button, .link, .switch, .toggle, .slider, .stepper, .menuButton, .popUpButton
    ]

    /// A catalog key or an identifier: words joined by dots with no space ("home.greeting", "clients.row.3"), or the
    /// element's own identifier. A web address ("bellohub.app") is a real thing to read and is left alone.
    static func looksLikeIdentifier(_ label: String, identifier: String) -> Bool {
        if !identifier.isEmpty, label == identifier, identifier.contains(".") { return true }
        guard label.range(of: "^[a-z][A-Za-z0-9]*(\\.[A-Za-z0-9]+)+$", options: .regularExpression) != nil else {
            return false
        }
        let domain = "\\.(app|com|net|org|io|br|pt|de|it|fr|es|mx|uk|tr|id|in)$"
        return label.range(of: domain, options: .regularExpression) == nil
    }

    /// An emoji drawn as one: a scalar shown as emoji by default, or one turned into an emoji by VS16. Digits and "#"
    /// are emoji-capable too, so `isEmoji` alone would flag every number.
    static func containsEmoji(_ text: String) -> Bool {
        let scalars = Array(text.unicodeScalars)
        for (index, scalar) in scalars.enumerated() {
            if scalar.properties.isEmojiPresentation { return true }
            let next = index + 1 < scalars.count ? scalars[index + 1] : nil
            if scalar.properties.isEmoji, next?.value == 0xFE0F { return true }
        }
        return false
    }

    /// A button or link whose drawn text the system exposes: its label starts with that text (case and spacing aside).
    /// Texts under four characters are left out: initials on an avatar ("MS"), a weekday's abbreviation ("seg") or a
    /// day number are not what she says to Voice Control, and the label spells them out on purpose.
    static func startsWithVisibleText(_ element: AuditedElement) -> Bool {
        guard [.button, .link].contains(element.type) else { return true }
        guard let visible = element.childTexts.map(normalized).first(where: { $0.count >= 4 }) else { return true }
        return normalized(element.label).hasPrefix(visible)
    }

    private static func normalized(_ text: String) -> String {
        text.lowercased().components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.joined(separator: " ")
    }
}
