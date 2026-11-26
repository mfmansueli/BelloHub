//
//  KnownFinding.swift
//  BelloHubUITests
//

import Foundation

/// A finding the audits already know about and the screen slice that fixes it (`AccessibilityFindings`). It keeps
/// the suite green while it waits for its fix, and nothing else: a new finding on the same screen still fails.
struct KnownFinding {
    /// The row of docs/plans/accessibility-findings.md (`F1-03`).
    let id: String
    /// A part of the screen name (`"home"` matches `"home, lower half"`).
    let screen: String
    /// `AuditFinding.Rule.description`: `hitRegion`, `label.separator`, `reach`, `header`.
    let rule: String
    /// The start of the identifier, or, for an element with none, a part of its label. Empty: any element.
    var element = ""
    /// Only in these localizations; `nil`: in all.
    var locales: Set<String>?
    /// Only at the largest text size.
    var largestTextOnly = false

    func matches(_ finding: AuditFinding) -> Bool {
        guard finding.rule.description == rule, finding.screen.name.contains(screen) else { return false }
        if let locales, !locales.contains(finding.screen.locale) { return false }
        if largestTextOnly, !finding.screen.largestText { return false }
        guard !element.isEmpty else { return true }
        guard let audited = finding.element else { return false }
        return audited.identifier.isEmpty ? audited.label.contains(element) : audited.identifier.hasPrefix(element)
    }
}
