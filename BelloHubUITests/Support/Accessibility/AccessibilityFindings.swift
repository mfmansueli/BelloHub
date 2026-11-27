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
    static let known: [KnownFinding] = homeCalendarAlerts + clientsRecordsOnboarding + designSystem

    /// F1: Home, Calendar, Alerts and the visit screens they open.
    private static let homeCalendarAlerts: [KnownFinding] = [
        KnownFinding(id: "F1-02", screen: "week", rule: "reach", element: "calendar.visit."),
        KnownFinding(id: "F1-03", screen: "running late", rule: "hitRegion|reach", element: "runningLate.tell.")
    ]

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

    /// D: the Design System's own components, in the catalog.
    private static let designSystem: [KnownFinding] = [
        KnownFinding(id: "D-01", screen: "catalog components", rule: "reach", sizes: [
            CGSize(width: 37, height: 44), CGSize(width: 41, height: 44)
        ])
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
