//
//  AuditIssueFilter.swift
//  BelloHubUITests
//

import XCTest

/// The audit reports that are not this app's to fix, each with the reason it was checked and left (one list for every
/// audit suite; before wave 5 each of the 17 suites kept its own copy). A suite's own exceptions stay in the suite
/// (`AuditExceptions`), next to the screen they describe.
enum AuditIssueFilter {
    /// The keyboard's prediction cells and buttons: the audit reports them whenever an Arabic or Hindi keyboard is up.
    static let systemKeyboardClasses = [
        "TUIPredictionViewCell", "UIAlternativeCandidatesButton", "UIScriptSwitcherButton"
    ]

    /// A pinned Continue bar covers the lower cards of a setup step while the audit enlarges the text in place, so it
    /// cannot see them grow (S12: Other, Barber, Massage on the profession step); the same cards pass at AX5.
    static let pinnedBarReach: CGFloat = 260

    /// Lines drawn short and read in full (`Text(verbatim:spokenAs:locale:)`: "Brazilian Glow · 1 h 30 min" is read
    /// "Brazilian Glow, 1 hour, 30 minutes", WCAG 3.1.4). The clipped-text heuristic lays out the spoken label, not the
    /// drawn text, so it reports the longer label as cut. Checked in the wave 5 Full run (AUD-2): the visit screen's
    /// service line was 185 x 20 pt at the default size and 220 x 172 pt at AX5, narrower than the ~255 pt its row
    /// leaves it and with no line limit, so the drawn text had room and wrapped. Only these identifiers: any other
    /// clipped text still fails.
    static let spokenLongerThanShown: Set<String> = ["appointment.service"]

    /// Why the issue is the system's or a heuristic's mistake, or `nil` when it is the app's.
    static func dismissal(
        kind: AuditIssueKind, element: AuditedElement?, detail: String, screen: AuditScreen, geometry: AuditGeometry
    ) -> String? {
        if systemKeyboardClasses.contains(where: { detail.contains($0) }) { return "system keyboard" }
        guard let element else { return "no element to point at" }
        if element.label.isEmpty, element.frame.isEmpty { return "not on screen" }
        if !geometry.isFullyVisible(element.frame) { return "not fully on screen: the next swipe audits it" }
        if geometry.isUnderKeyboard(element.frame) { return "system keyboard" }
        if !geometry.logo.isEmpty, geometry.logo.contains(element.frame) { return "the logo keeps its size" }
        if kind == .description, geometry.isInsideDatePicker(element.frame) { return "the system's date picker" }
        if kind == .clipped || kind == .dynamicType {
            return textSizeDismissal(kind: kind, element: element, detail: detail, geometry: geometry)
        }
        return nil
    }

    private static func textSizeDismissal(
        kind: AuditIssueKind, element: AuditedElement, detail: String, geometry: AuditGeometry
    ) -> String? {
        if geometry.isInNavigationBar(element.frame) { return "system bar text (Liquid Glass bars size their own)" }
        let fields: Set<XCUIElement.ElementType> = [.textField, .secureTextField, .searchField, .textView, .datePicker]
        if fields.contains(element.type) { return "a field scrolls or grows with its text" }
        if kind == .dynamicType, element.type == .staticText, !element.label.isEmpty,
           element.label.allSatisfy(\.isNumber) {
            return "an insight tile's figure, capped at AX2 on purpose (InsightTile)"
        }
        if kind == .dynamicType, isAvatarInitials(element) {
            return "an avatar's initials, capped on purpose so they fit the circle"
        }
        if kind == .dynamicType, let top = geometry.pinnedBarTop, element.frame.maxY > top - pinnedBarReach {
            return "under the pinned Continue bar while the audit enlarges the text"
        }
        if kind == .clipped, spokenLongerThanShown.contains(element.identifier) {
            return "the spoken label says the duration in full, the drawn line is shorter (spokenLongerThanShown)"
        }
        if kind == .clipped, TallScript.contains(element.label), TallScript.isForecast(detail) {
            return "a forecast for Arabic or Devanagari text measured with Latin metrics (TallScript)"
        }
        return nil
    }

    /// One to three capital letters in a square of at most 64 pt: the initials of an avatar (`ClientAvatar`, the
    /// Quick access button).
    static func isAvatarInitials(_ element: AuditedElement) -> Bool {
        let label = element.label
        let frame = element.frame
        return (1...3).contains(label.count) && label.allSatisfy { $0.isUppercase }
            && abs(frame.width - frame.height) < 2 && frame.width <= 64
    }
}
