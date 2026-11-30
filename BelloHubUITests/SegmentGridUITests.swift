//
//  SegmentGridUITests.swift
//  BelloHubUITests
//

import XCTest

/// D136 (owner 2026-11-30, IMG_7884, replacing D124's two rows): the record's four sections stay in sight in one
/// row: the system segments while every word fits, otherwise one row of four cells, in Portuguese,
/// English, German and Arabic, at the default size and AX3, light and dark. Each case keeps its screenshot, switches
/// to Photos by tapping where its cell is, and reads the switch back as one control whose value is the chosen section.
@MainActor
final class SegmentGridUITests: XCTestCase {
    private static let sizes: [String: String?] = ["default": nil, "ax3": "UICTContentSizeCategoryAccessibilityL"]

    override func setUp() async throws {
        // Every language, size and theme is shot, even after one fails.
        continueAfterFailure = true
    }

    func testRecordSectionsStayInSight() {
        for locale in ["pt-BR", "en", "de", "ar"] {
            for (sizeName, size) in Self.sizes.sorted(by: { $0.key < $1.key }) {
                for theme in ["light", "dark"] {
                    checkSections(locale: locale, sizeName: sizeName, size: size, theme: theme)
                }
            }
        }
    }

    // MARK: - Helpers

    private func checkSections(locale: String, sizeName: String, size: String?, theme: String) {
        let tag = "seg2-\(locale)-\(sizeName)-\(theme)"
        let app = XCUIApplication.launchedForUITests(
            locale: locale, textSize: size,
            arguments: ["-uiSeed", "clientWithHealth", "-uiRecords"] + (theme == "dark" ? ["-uiDark"] : [])
        )
        defer { app.terminate() }
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 15), "\(tag): no Home")
        app.openClientsTab()
        let row = app.clientRows.firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 15), "\(tag): no client row")
        row.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 10), "\(tag): no record")

        let form = app.segmentedChoiceForm("clientRecord.sections", timeout: 8)
        XCTAssertNotNil(form, "\(tag): no section switch")
        let switcher = app.descendants(matching: .any).matching(identifier: "clientRecord.sections").firstMatch
        XCTAssertTrue(app.scrollUntilExists(switcher), "\(tag): the switch is off screen")
        app.bringIntoView(switcher)
        keepScreenshot(app, named: "\(tag)-\(Self.name(form))")
        // The owner's case: up to AX3 in these four languages a section never hides in a menu.
        XCTAssertNotEqual(form, .menu, "\(tag): the sections became a menu")

        guard case let .grid(_, rows) = form else { return }
        XCTAssertEqual(rows, 1, "\(tag): the sections took more than one row")
        let before = switcher.value as? String ?? ""
        app.showRecordSection(1)
        XCTAssertTrue(
            XCUIElement.poll(timeout: 5) { (switcher.value as? String ?? "") != before },
            "\(tag): Photos was not chosen, still '\(before)'"
        )
        keepScreenshot(app, named: "\(tag)-grid-photos")
        app.showRecordSection(0)
        XCTAssertTrue(XCUIElement.poll(timeout: 5) { (switcher.value as? String ?? "") == before },
                      "\(tag): back to History")
    }

    private static func name(_ form: XCUIApplication.SegmentedChoiceForm?) -> String {
        switch form {
        case .segments: "segments"
        case let .grid(columns, rows): "grid-\(columns)x\(rows)"
        case .menu: "menu"
        case nil: "none"
        }
    }
}
