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
    /// The left-to-right, right-to-left and Arabic letter marks, invisible like the isolates.
    static let directionMarks: Set<UInt32> = [0x200E, 0x200F, 0x061C]

    /// The label rules this element breaks.
    static func problems(of element: AuditedElement) -> [LabelRule] {
        let label = element.label
        var found: [LabelRule] = []
        if label.isEmpty {
            if element.isEnabled, !element.isInsideNamedControl, Self.namedControls.contains(element.type) {
                found.append(.emptyLabel)
            }
            return found
        }
        if looksLikeIdentifier(label, identifier: element.identifier) { found.append(.identifierLike) }
        if label.contains(where: { separators.contains($0) }) { found.append(.separator) }
        if label.unicodeScalars.contains(where: { isolates.contains($0.value) }) { found.append(.isolateMarks) }
        if label.range(of: "\\b[0-9]{4}-[0-9]{2}-[0-9]{2}\\b", options: .regularExpression) != nil {
            found.append(.isoDate)
        }
        if containsEmoji(label) { found.append(.emoji) }
        if !containsVisibleText(element) { found.append(.labelInName) }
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
    /// A link that is an address written in a sentence (a policy's web or e-mail address) is left out too: WCAG 2.5.8
    /// exempts targets inline in text, whose size the line of text sets.
    static func isOutOfReach(_ element: AuditedElement, minimum: CGFloat) -> Bool {
        guard element.isControl, element.isEnabled, !element.isInSystemBar, !element.isSystemSized,
              !element.frame.isEmpty else { return false }
        if element.type == .link, isAddress(element.label) { return false }
        return min(element.frame.width, element.frame.height) < minimum - 1
    }

    // MARK: - Rules

    private static let namedControls: Set<XCUIElement.ElementType> = [
        .button, .link, .switch, .toggle, .slider, .stepper, .menuButton, .popUpButton
    ]

    /// A catalog key or an identifier: words joined by dots with no space ("home.greeting", "clients.row.3"), or the
    /// element's own identifier. A web address ("bellohub.app") is a real thing to read and is left alone.
    static func looksLikeIdentifier(_ label: String, identifier: String) -> Bool {
        if isAddress(label) { return false }
        if !identifier.isEmpty, label == identifier, identifier.contains(".") { return true }
        guard label.range(of: "^[a-z][A-Za-z0-9]*(\\.[A-Za-z0-9]+)+$", options: .regularExpression) != nil else {
            return false
        }
        let domain = "\\.(app|com|net|org|io|br|pt|de|it|fr|es|mx|uk|tr|id|in)$"
        return label.range(of: domain, options: .regularExpression) == nil
    }

    /// A web or e-mail address, read as it is written.
    static func isAddress(_ text: String) -> Bool {
        let mail = "^\\S+@\\S+\\.\\S+$"
        if text.contains("://") || text.hasPrefix("mailto:") { return true }
        return text.range(of: mail, options: .regularExpression) != nil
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

    /// A button or link whose drawn text the system exposes: its label contains that text (case, punctuation, spacing
    /// and isolate marks aside). WCAG 2.5.3 asks for "contains"; "starts with" is only its advice, and the composed
    /// labels say the client's name first on purpose (a visit block: "Julia Mendes, Deep Cleansing, 10:30"). Texts
    /// under four characters are left out: initials on an avatar ("MS") and day numbers are spelled out on purpose.
    /// So are texts with no letter: a count drawn in digits ("0/13") is read in words ("0 of 13 filled").
    static func containsVisibleText(_ element: AuditedElement) -> Bool {
        guard [.button, .link].contains(element.type) else { return true }
        guard let visible = element.childTexts.map(normalized).first(where: { text in
            text.count >= 4 && text.contains(where: \.isLetter)
        }) else { return true }
        return normalized(element.label).contains(visible)
    }

    /// The system draws these and decides where they answer: the sheet's grabber (100 x 24, centred) and a list row's
    /// reorder grip (about 27 pt wide, a row tall, at the row's edge). Their labels are the system's own words in each
    /// language, so they are found by shape, and only without an identifier (the app's own narrow buttons have one).
    static func isSystemDrawnShape(
        _ frame: CGRect, type: XCUIElement.ElementType, identifier: String, in window: CGRect
    ) -> Bool {
        guard type == .button, identifier.isEmpty, !window.isEmpty else { return false }
        // The grabber is 100 x 24 on a 402 pt screen and 95 x 23 on the iPhone 17e (390 pt).
        let grabber = (93...102).contains(frame.width) && (22...26).contains(frame.height)
            && abs(frame.midX - window.midX) < 2
        let nearEdge = frame.minX - window.minX < 60 || window.maxX - frame.maxX < 60
        let grip = (20...30).contains(frame.width) && frame.height >= 43 && nearEdge
        return grabber || grip
    }

    private static func normalized(_ text: String) -> String {
        let kept = text.lowercased().unicodeScalars.map { scalar -> String in
            if isolates.contains(scalar.value) || directionMarks.contains(scalar.value) { return "" }
            return CharacterSet.punctuationCharacters.contains(scalar) ? " " : String(scalar)
        }.joined()
        return kept.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.joined(separator: " ")
    }
}
