//
//  DesignCatalogAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of the Design Catalog (every audit type but pixel contrast, and the sweeps) in the audit
/// localizations, at the default size and at AX5
/// (the largest Dynamic Type size). Slow, so it runs in the Full plan and is skipped by UISmoke.
/// Exit criterion of stage S1: the catalog renders without clipped text at AX5 and in `ar` and `hi`.
@MainActor
final class DesignCatalogAuditUITests: XCTestCase {
    private static let sections = ["typography", "buttons", "components"]
    private static let locales = AuditRun.locales

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testNoClippedTextAtDefaultSize() throws {
        try audit(largestText: false)
    }

    func testNoClippedTextAtLargestSize() throws {
        try audit(largestText: true)
    }

    /// Xcode's Double-Length pseudolanguage doubles every localized string, a stand-in for German and French
    /// expansion (+35 % and +25 %) with room to spare.
    func testNoClippedTextWithDoubleLengthStrings() throws {
        try audit(largestText: false, locales: ["en"], extraArguments: ["-NSDoubleLocalizedStrings", "YES"])
    }

    private func audit(largestText: Bool, locales: [String]? = nil, extraArguments: [String] = []) throws {
        for locale in locales ?? Self.locales {
            for section in Self.sections {
                let app = XCUIApplication.launchedForUITests(
                    locale: locale, largestText: largestText,
                    arguments: ["-designCatalog", "-catalogSection", section] + extraArguments
                )
                XCTAssertTrue(app.otherElements["catalog.root"].waitForExistence(timeout: 5),
                              "\(locale) \(section) did not render")
                let tag = AuditRun.tag(locale: locale, largestText: largestText)
                // The catalog is one long sample page under a debug launch flag, with no screen heading of its own.
                // It sets its own text size (its size switch, `DesignCatalogView` `.dynamicTypeSize`), so the Dynamic
                // Type audit reads every sample as "unsupported"; the screens' own audits measure Dynamic Type.
                var options = AuditOptions()
                options.needsHeader = false
                options.exceptions.custom = { kind, _ in kind == .dynamicType }
                try app.auditAccessibility("\(tag) catalog \(section)", options)
                app.terminate()
            }
        }
    }
}
