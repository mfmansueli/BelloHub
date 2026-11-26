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
        KnownFinding(id: "F2-10", screen: "about", rule: "label.emoji"),
        KnownFinding(
            id: "F2-11", screen: "services|add-ons|products|credentials|quick replies|availability|record fields"
                + "|stop confirmation|profile, |knowledge|recovery key",
            rule: "dynamicType", detail: "partially unsupported"
        ),
        KnownFinding(id: "F2-12", screen: "stop confirmation", rule: "header"),
        KnownFinding(id: "F2-13", screen: "camera", rule: "hitRegion", element: "treatmentFlow.camera.flashToggle"),
        KnownFinding(id: "F2-14", screen: "tag sheet|field sheet", rule: "label.emptyLabel",
                     sizes: [CGSize(width: 134, height: 44)]),
        KnownFinding(id: "F2-15", screen: "", rule: "reach", element: "treatmentFlow.|visitForm."),
        KnownFinding(
            id: "F2-16", screen: "", rule: "reach",
            element: "addOnEditor.minutesMenu|availability.breakSheet.appliesPicker|availability.bufferPicker"
                + "|availability.dayOffSheet.kindPicker|importClients.mapping.|languageRegion.appLanguageMenu"
                + "|privacy.lockAfterMenu|serviceEditor.durationMenu|serviceEditor.patchHoursMenu"
                + "|workplace.countryPicker"
        ),
        KnownFinding(id: "F2-17", screen: "choose contacts", rule: "reach", element: "importClients.selectAllButton"),
        KnownFinding(id: "F2-18", screen: "mapping", rule: "label.labelInName", element: "importClients.mapping.")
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
