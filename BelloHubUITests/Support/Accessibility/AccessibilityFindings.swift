//
//  AccessibilityFindings.swift
//  BelloHubUITests
//

import CoreGraphics
import Foundation

/// The findings the audits know about and that wait for a screen slice (wave 5 R4: F1 Home, Calendar, Alerts; F2
/// Clients, records, More, onboarding; V the composed labels). Each entry is a row of
/// docs/plans/accessibility-findings.md: the slice that fixes it deletes the entry in the same change, and the suite
/// then proves the fix. Never add an entry to make a new failure pass: fix it, or list it there first with its size.
enum AccessibilityFindings {
    static let known: [KnownFinding] = homeCalendarAlerts + clientsRecordsOnboarding

    /// F1: Home, Calendar, Alerts and the visit screens they open.
    private static let homeCalendarAlerts: [KnownFinding] = [
        KnownFinding(
            id: "F1-01", screen: "day|week|calendar row", rule: "label.emptyLabel",
            sizes: [CGSize(width: 38, height: 36), CGSize(width: 43, height: 36)]
        ),
        KnownFinding(id: "F1-02", screen: "week", rule: "reach", element: "calendar.visit."),
        KnownFinding(id: "F1-03", screen: "running late", rule: "hitRegion|reach", element: "runningLate.tell."),
        KnownFinding(
            id: "F1-04", screen: "queue", rule: "label.emptyLabel",
            sizes: [CGSize(width: 44, height: 44), CGSize(width: 43, height: 44)]
        )
    ]

    /// F2: Clients, the client record, More and onboarding.
    private static let clientsRecordsOnboarding: [KnownFinding] = [
        KnownFinding(id: "F2-01", screen: "profile, ", rule: "dynamicType"),
        KnownFinding(id: "F2-02", screen: "knowledge", rule: "dynamicType"),
        KnownFinding(
            id: "F2-03", screen: "list", rule: "dynamicType", element: "clients.registrationLine.", locales: ["hi"]
        ),
        KnownFinding(id: "F2-04", screen: "signIn", rule: "dynamicType", element: "hub", largestTextOnly: true),
        KnownFinding(id: "F2-05", screen: "edit", rule: "hitRegion|reach", element: "clientEdit.birthdayClearButton"),
        KnownFinding(id: "F2-06", screen: "edit", rule: "label.emptyLabel", sizes: [CGSize(width: 115, height: 52)]),
        KnownFinding(
            id: "F2-07", screen: "profile|record ", rule: "label.emptyLabel", sizes: [CGSize(width: 48, height: 36)]
        ),
        KnownFinding(
            id: "F2-08", screen: "record information", rule: "reach",
            element: "clientProfile.knowledgeEditButton|clientRecord.info.editDetails|clientRecord.info.book"
        ),
        KnownFinding(
            id: "F2-09", screen: "incident|correction|first service", rule: "reach",
            element: "incident.visitPicker|recordHistory.correction.fieldPicker|onboarding.services.firstMenu"
                + "|onboarding.services.durationMenu"
        ),
        KnownFinding(id: "F2-10", screen: "about", rule: "label.emoji")
    ]

    /// Label rules reported (`A11Y-DEFERRED` lines) but not failing yet, with the slice whose change makes them pass.
    /// The composed labels join their parts with "·" and wrap names and numbers in isolate marks on purpose today;
    /// `SpokenLabel` (AX-D) and its adoption (AX-V, R4) remove both from what VoiceOver reads.
    static let deferredRules: [String: String] = [
        "label.separator": "AX-V adopts SpokenLabel (R4)",
        "label.isolateMarks": "AX-V adopts SpokenLabel (R4)"
    ]

    static func known(_ finding: AuditFinding) -> KnownFinding? {
        known.first { $0.matches(finding) }
    }
}
