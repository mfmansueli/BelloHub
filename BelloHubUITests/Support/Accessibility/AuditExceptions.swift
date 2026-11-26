//
//  AuditExceptions.swift
//  BelloHubUITests
//

import XCTest

/// A suite's own false positives, each documented in the suite next to the screen it describes. Identifiers match by
/// part and without case (`"phonefield"` covers `newClient.phoneField` and `clientEdit.confirmPhoneField`).
struct AuditExceptions {
    var clipped: [String] = []
    var dynamicType: [String] = []
    var description: [String] = []
    /// Anything else, decided with the app at hand (the calendar's timeline blocks).
    var custom: (@MainActor (AuditIssueKind, AuditedElement) -> Bool)?

    @MainActor
    func ignores(_ kind: AuditIssueKind, _ element: AuditedElement) -> Bool {
        let parts: [String] = switch kind {
        case .clipped: clipped
        case .dynamicType: dynamicType
        case .description: description
        default: []
        }
        let identifier = element.identifier.lowercased()
        if !identifier.isEmpty, parts.contains(where: { identifier.contains($0.lowercased()) }) { return true }
        return custom?(kind, element) ?? false
    }
}
