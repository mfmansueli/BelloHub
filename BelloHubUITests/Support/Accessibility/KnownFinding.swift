//
//  KnownFinding.swift
//  BelloHubUITests
//

import CoreGraphics
import Foundation

/// A finding the audits already know about and the screen slice that fixes it (`AccessibilityFindings`). It keeps
/// the suite green while it waits for its fix, and nothing else: a new finding on the same screen still fails.
/// `screen`, `rule` and `element` take alternatives separated by "|" ("day|week").
struct KnownFinding {
    /// The row of docs/plans/accessibility-findings.md (`F1-03`).
    let id: String
    /// A part of the screen name (`"home"` matches `"home, lower half"`).
    let screen: String
    /// `AuditFinding.Rule.description`: `hitRegion`, `label.separator`, `reach`, `header`.
    let rule: String
    /// The start of the identifier, or, for an element with none, a part of its label. Empty: any element.
    var element = ""
    /// Only elements of these sizes (one point either way): an element with no identifier and no label, such as a
    /// toolbar item with no name, is told apart by its size.
    var sizes: [CGSize] = []
    /// Only findings whose detail contains this ("partially unsupported"). Empty: any.
    var detail = ""
    /// Only in these localizations; `nil`: in all.
    var locales: Set<String>?
    /// Only at the largest text size.
    var largestTextOnly = false

    func matches(_ finding: AuditFinding) -> Bool {
        guard Self.any(rule, { finding.rule.description == $0 }),
              Self.any(screen, { finding.screen.name.contains($0) }) else { return false }
        if let locales, !locales.contains(finding.screen.locale) { return false }
        if largestTextOnly, !finding.screen.largestText { return false }
        if !detail.isEmpty, !finding.detail.contains(detail) { return false }
        if !sizes.isEmpty {
            guard let frame = finding.element?.frame, sizes.contains(where: { Self.isClose($0, frame.size) }) else {
                return false
            }
        }
        guard !element.isEmpty else { return true }
        guard let audited = finding.element else { return false }
        return Self.any(element) {
            audited.identifier.isEmpty ? audited.label.contains($0) : audited.identifier.hasPrefix($0)
        }
    }

    /// Empty: anything (`String.contains("")` is false, so an empty alternative never reaches `test`).
    private static func any(_ alternatives: String, _ test: (String) -> Bool) -> Bool {
        alternatives.isEmpty || alternatives.split(separator: "|").map(String.init).contains(where: test)
    }

    private static func isClose(_ size: CGSize, _ other: CGSize) -> Bool {
        abs(size.width - other.width) <= 1 && abs(size.height - other.height) <= 1
    }
}
