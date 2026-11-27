//
//  AccessibilityFindings.swift
//  BelloHubUITests
//

import CoreGraphics
import Foundation

/// The findings the audits know about and that wait for a screen slice (wave 5 R4: F1 Home, Calendar, Alerts; F2
/// Clients, records, More, onboarding; V the spoken labels of the screens F2 owns). Each entry is a row of
/// docs/plans/accessibility-findings.md: the slice that fixes it deletes the entry in the same change, and the suite
/// then proves the fix. Never add an entry to make a new failure pass: fix it, or list it there first with its size.
enum AccessibilityFindings {
    static let known: [KnownFinding] = homeCalendarAlerts + clientsRecordsOnboarding + spokenLabels + designSystem

    /// F1: Home, Calendar, Alerts and the visit screens they open. Empty since AX-F1 (F1-02 the week grid's 24 pt
    /// blocks, F1-03 the running-late link's 44 pt frame): the audits now guard both.
    private static let homeCalendarAlerts: [KnownFinding] = []

    /// F2: Clients, the client record, More and onboarding.
    private static let clientsRecordsOnboarding: [KnownFinding] = [
        KnownFinding(id: "F2-01", screen: "profile, ", rule: "dynamicType"),
        KnownFinding(id: "F2-02", screen: "knowledge", rule: "dynamicType"),
        KnownFinding(
            id: "F2-03", screen: "list", rule: "dynamicType", element: "clients.registrationLine.", locales: ["hi"]
        ),
        KnownFinding(id: "F2-04", screen: "signIn", rule: "dynamicType", element: "hub", largestTextOnly: true),
        // F2-09: the onboarding half waits for TS-06 (Screens/Onboarding); incident and correction are fixed (AX-F2).
        KnownFinding(
            id: "F2-09", screen: "first service", rule: "reach",
            element: "onboarding.services.firstMenu|onboarding.services.durationMenu"
        ),
        KnownFinding(id: "F2-10", screen: "about", rule: "label.emoji"),
        KnownFinding(
            id: "F2-11", screen: "services|add-ons|products|credentials|quick replies|availability|record fields"
                + "|stop confirmation|profile, |knowledge|recovery key",
            rule: "dynamicType", detail: "partially unsupported"
        )
    ]

    /// V: "·" and bidi isolate marks still read in the labels of the screens AX-F2 and TS-06 had open while AX-V
    /// adopted `SpokenLabel` (Home, Calendar, Alerts, the inbox, the visit screens and the follow-up queue are
    /// guarded). Each entry goes when its screen reads through `Text(spoken:locale:)` or `SpokenLabel.join`.
    private static let spokenLabels: [KnownFinding] = [
        KnownFinding(
            id: "V-01", screen: "list|new client|edit|merge|knowledge|empty list",
            rule: "label.separator|label.isolateMarks"
        ),
        KnownFinding(
            id: "V-02", screen: "profile|record information|record photos|record documents",
            rule: "label.separator|label.isolateMarks"
        ),
        KnownFinding(
            id: "V-03", screen: "language and region|plan|privacy", rule: "label.separator|label.isolateMarks"
        ),
        KnownFinding(id: "V-04", screen: "recovery key", rule: "label.separator", element: "recoveryKey.word.|•")
    ]

    /// D: the Design System's own components, in the catalog.
    private static let designSystem: [KnownFinding] = [
        KnownFinding(id: "D-01", screen: "catalog components", rule: "reach", sizes: [
            CGSize(width: 37, height: 44), CGSize(width: 41, height: 44)
        ])
    ]

    static func known(_ finding: AuditFinding) -> KnownFinding? {
        known.first { $0.matches(finding) }
    }
}
