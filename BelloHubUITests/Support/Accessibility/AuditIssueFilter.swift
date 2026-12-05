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

    /// Lines that say a duration in full to VoiceOver ("Next up, in 31 minutes", WCAG 3.1.4) and short on screen
    /// ("Next up · in 31 min"): the clipped-text audit measures the longer spoken label against the frame of the
    /// shorter line, so it reports a line the screen shows whole (LocalizationScreenshotUITests looks at it in every
    /// localization, 35bd4222). Only the identifiers listed here; any other clipped line still fails.
    /// `appointment.service` ("Brazilian Glow · 1 h 30 min", read "1 hour, 30 minutes"; AUD-2): 185 x 20 pt at the
    /// default size and 220 x 172 pt at AX5 in the wave 5 Full run, narrower than the ~255 pt its row leaves and with
    /// no line limit, so the drawn line had room. `reschedule.service` (the same line on Reschedule's visit card, "Glow
    /// Facial · 1 h" read "1 hora"; w5-cal): 107 x 20 pt in pt-BR at the default size, wrapped whole at AX5.
    static let spokenLongerThanShown: Set<String> = ["home.next.client", "appointment.service", "reschedule.service"]

    /// A pinned Continue bar covers the lower cards of a setup step while the audit enlarges the text in place, so it
    /// cannot see them grow (S12: Other, Barber, Massage on the profession step); the same cards pass at AX5.
    static let pinnedBarReach: CGFloat = 260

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
        return kind == .dynamicType
            ? heldSizeDismissal(element: element, detail: detail, geometry: geometry)
            : clippedDismissal(element: element, detail: detail)
    }

    /// Text that stops growing on purpose, or that the audit cannot see grow.
    private static func heldSizeDismissal(
        element: AuditedElement, detail: String, geometry: AuditGeometry
    ) -> String? {
        let held = detail.contains("partially unsupported")
        if element.type == .staticText, !element.label.isEmpty, element.label.allSatisfy(\.isNumber) {
            return "an insight tile's figure, capped at AX2 on purpose (InsightTile)"
        }
        if isAvatarInitials(element) {
            return "an avatar's initials, capped on purpose so they fit the circle"
        }
        // A native list drops the rows that leave the screen. The audit makes the text larger in place, which pushes
        // the lower rows off the screen; the list drops them, and the audit then reports them as text that does not
        // grow. Proved on 2026-12-05: the same rows passed in a plain stack and failed in a lazy one, and the record's
        // History passed once its short list was a plain stack. A fixed size reads "unsupported" and still fails.
        if held, geometry.isInsideList(element.frame) {
            return "a row of a native list, pushed off the screen while the audit enlarges the text in place"
        }
        // A row's title of her own words (ListRowContent's `titleWords`, a WordFitTitle) grows until its longest word
        // no longer fits the line, then holds that size so no word breaks in the middle (pt-BR "Consentimento de
        // tratamento", de "Behandlungseinwilligung"). A fixed size reads "unsupported" and still fails.
        if held, element.identifier == "listRow.titleWords" {
            return "a row title that holds a smaller size so no word breaks (WordFitTitle)"
        }
        // D136: a one-row choice's words grow until the longest no longer fits its segment whole, then hold that
        // size, and a long press shows the option large (Large Content Viewer), as the system tab bar and segmented
        // control do. The audit reads the hold as "partially unsupported" (pt-BR record tabs, "Histórico"), and at AX5,
        // where the words already hold well below the chosen size, as "unsupported" ("Histórico", "Fotos", "Sobre",
        // "Documentos"). Both are the owner's choice (D136: one row, every word whole). A word cut in its segment
        // ("Text clipped") still fails.
        if geometry.isInsideSegmentGrid(element.frame) {
            return "a segment of a one-row choice, held where every option fits whole (SegmentGrid, D136)"
        }
        if let top = geometry.pinnedBarTop, element.frame.maxY > top - pinnedBarReach {
            return "under the pinned Continue bar while the audit enlarges the text"
        }
        return nil
    }

    /// Text the audit forecasts as cut that is whole.
    private static func clippedDismissal(element: AuditedElement, detail: String) -> String? {
        // Words that end with an ellipsis the app wrote: a preview of more options ("Oily, Dry, Combination…",
        // VisitFieldText), not a cut. A cut text keeps its whole words in its label, so its label never ends so.
        if element.label.hasSuffix("…") {
            return "words that end with the app's own ellipsis, a preview of more options"
        }
        if spokenLongerThanShown.contains(element.identifier) {
            return "a duration spoken in full and shown short (spokenLongerThanShown)"
        }
        if TallScript.contains(element.label), TallScript.isForecast(detail) {
            return "a forecast for Arabic or Devanagari text measured with Latin metrics (TallScript)"
        }
        return nil
    }

    /// One to three capital letters in a square of at most 100 pt: the initials of an avatar (`ClientAvatar`, the
    /// Quick access button, the 100 pt photo of the record's hero).
    static func isAvatarInitials(_ element: AuditedElement) -> Bool {
        let label = element.label
        let frame = element.frame
        return (1...3).contains(label.count) && label.allSatisfy { $0.isUppercase }
            && abs(frame.width - frame.height) < 2 && frame.width <= 100
    }
}
