//
//  AuditFinding.swift
//  BelloHubUITests
//

import CoreGraphics
import Foundation

/// One thing an audited screen got wrong: an Xcode audit issue, a label rule, a control out of reach or a screen
/// with no heading.
struct AuditFinding {
    enum Rule: Hashable, CustomStringConvertible {
        case audit(AuditIssueKind)
        case label(LabelRule)
        case reach(ReachSize)
        case header

        /// The name the known findings use: `hitRegion`, `label.separator`, `reach`, `header`.
        var description: String {
            switch self {
            case .audit(let kind): kind.rawValue
            case .label(let rule): "label.\(rule.rawValue)"
            case .reach: "reach"
            case .header: "header"
            }
        }
    }

    let screen: AuditScreen
    let rule: Rule
    let element: AuditedElement?
    let detail: String

    /// One tab-separated line: localization, size, screen, rule, identifier, label, frame, detail, element type.
    var reportLine: String {
        let frame = element.map { element -> String in
            let box = element.frame
            return "\(Int(box.minX)),\(Int(box.minY)) \(Int(box.width))x\(Int(box.height))"
        }
        let fields = [
            screen.locale, screen.largestText ? "AX5" : "default", screen.name, rule.description,
            element?.identifier ?? "", element?.label ?? "", frame ?? "", detail, element?.typeName ?? ""
        ]
        return fields.map { $0.replacingOccurrences(of: "\t", with: " ").replacingOccurrences(of: "\n", with: " ") }
            .joined(separator: "\t")
    }

    var message: String {
        let what = [element?.identifier, element?.label].compactMap { $0 }.filter { !$0.isEmpty }
        let frame = element.map { " \($0.frame)" } ?? ""
        return "[\(screen)] \(rule): \(what.joined(separator: " | "))\(frame) -- \(detail)"
    }
}
