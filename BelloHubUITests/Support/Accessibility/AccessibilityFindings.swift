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
    static let known: [KnownFinding] = homeCalendarAlerts + clientsRecordsOnboarding

    /// F1: Home, Calendar, Alerts and the visit screens they open. Empty since AX-F1 (F1-02 the week grid's 24 pt
    /// blocks, F1-03 the running-late link's 44 pt frame): the audits now guard both.
    private static let homeCalendarAlerts: [KnownFinding] = []

    /// F2: Clients, the client record, More and onboarding.
    private static let clientsRecordsOnboarding: [KnownFinding] = [
        // What is left of F2-11: native list rows and headers with no arrangement of their own to swap, and screens no
        // audit has run on since the last change.
        KnownFinding(
            id: "F2-11", screen: "services|record fields|availability|quick replies|stop confirmation|recovery key",
            rule: "dynamicType", detail: "partially unsupported"
        ),
        // F2-11, the field sheet's "Options" header (accessibility-findings.md, MoreAudit field sheet: "header open"):
        // a native list's section header at the foot of the screen, read "unsupported" at the default size once the
        // audit's larger text pushes it out of the list (W8 run: 370 x 28 pt). Its size only, so a row still fails.
        KnownFinding(
            id: "F2-11", screen: "field sheet, options", rule: "dynamicType",
            sizes: [CGSize(width: 370, height: 28)]
        )
    ]

    static func known(_ finding: AuditFinding) -> KnownFinding? {
        known.first { $0.matches(finding) }
    }
}
