//
//  AccessibilityFindings.swift
//  BelloHubUITests
//

import Foundation

/// The findings the audits know about and that wait for a screen slice (wave 5 R4: F1 Home, Calendar, Alerts; F2
/// Clients, records, More, onboarding; V the composed labels). Each entry is a row of
/// docs/plans/accessibility-findings.md: the slice that fixes it deletes the entry in the same change, and the suite
/// then proves the fix. Never add an entry to make a new failure pass: fix it, or list it there first with its size.
enum AccessibilityFindings {
    static let known: [KnownFinding] = []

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
