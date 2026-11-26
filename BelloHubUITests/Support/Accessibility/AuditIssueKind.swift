//
//  AuditIssueKind.swift
//  BelloHubUITests
//

import XCTest

/// The audit types by name, so reports, known findings and the rules can say which one they mean.
enum AuditIssueKind: String, CaseIterable {
    case clipped, description, dynamicType, hitRegion, elementDetection, trait, contrast, other

    init(_ type: XCUIAccessibilityAuditType) {
        switch type {
        case .textClipped: self = .clipped
        case .sufficientElementDescription: self = .description
        case .dynamicType: self = .dynamicType
        case .hitRegion: self = .hitRegion
        case .elementDetection: self = .elementDetection
        case .trait: self = .trait
        case .contrast: self = .contrast
        default: self = .other
        }
    }

    /// Every audit type except pixel-sampled contrast (parity item 2). The contrast audit flagged ink #272522 on white
    /// (15:1) and every body text of three screens (2026-10-10): contrast stays measured exactly, pair by pair, light,
    /// dark and Increase Contrast, by `PaletteContrastTests` and the screen contrast suites (CLAUDE.md section 5).
    static let audited: XCUIAccessibilityAuditType = .all.subtracting(.contrast)
}
