//
//  LanguageRegionRowsUITests.swift
//  BelloHubUITests
//

import XCTest

/// QA-1 item 6 (owner, 2026-11-28): in Portuguese, the choice rows of Language and region show their whole text: the
/// title and the value on one line each when both fit (the region row with "Itália" wrapped its title into two lines
/// beside a short value), the value under the title when they do not (the business time zone). Every row is read
/// back from the screenshot (`ChoiceRowReading`), and the screenshot and the measures are kept, failing or not.
@MainActor
final class LanguageRegionRowsUITests: XCTestCase {
    override func setUp() async throws {
        // Every row is measured, even after one fails.
        continueAfterFailure = true
    }

    func testTheChoiceRowsShowTheirWholeTextInPortuguese() {
        let app = XCUIApplication.launchedForUITests(locale: "pt-BR", arguments: ["-uiSeed", "onboarded"])
        openLanguageAndRegion(app)
        // As on her iPhone: the app in Portuguese chosen here, not "Same as iPhone".
        choose(
            "Português (Brasil)", from: "languageRegion.appLanguageMenu", prefix: "languageRegion.appLanguage.", in: app
        )
        check("languageRegion.appLanguageMenu", title: "Idioma", in: app, named: "appLanguage")
        check("languageRegion.regionRow", title: "Região do negócio", in: app, named: "region-Brasil")
        check("languageRegion.timeZoneMenu", title: "Fuso horário do negócio", in: app, named: "timeZone")
        check("languageRegion.languageMenu", title: "Idioma", in: app, named: "businessLanguage")
        // Her region, Italy (not saved: the test never taps Save).
        choose("Itália", from: "languageRegion.regionRow", prefix: "languageRegion.region.", in: app)
        check("languageRegion.regionRow", title: "Região do negócio", in: app, named: "region-Italia")
        // Italy has at most five zones, so the time zone is the menu row (`MenuRow`), not the pushed list Brazil's
        // many zones get: both paths keep the title and the zone whole.
        check("languageRegion.timeZoneMenu", title: "Fuso horário do negócio", in: app, named: "timeZone-Italia")
        check("languageRegion.languageMenu", title: "Idioma", in: app, named: "businessLanguage-Italia")
    }

    // MARK: - Helpers

    private func openLanguageAndRegion(_ app: XCUIApplication) {
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "no Home")
        app.tab(4).tap()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["more.accountRow"]), "no Account row")
        app.tapButton("more.accountRow")
        let row = app.buttons["account.languageRegionRow"]
        XCTAssertTrue(app.scrollUntilExists(row), "no Language and region row")
        app.bringIntoView(row)
        app.tapButton("account.languageRegionRow")
        XCTAssertTrue(app.buttons["languageRegion.saveButton"].waitToExist(timeout: 8), "Language and region")
    }

    /// Opens a choice row's list and picks the option whose label starts with `option`.
    private func choose(_ option: String, from row: String, prefix: String, in app: XCUIApplication) {
        let link = app.buttons[row]
        XCTAssertTrue(app.scrollUntilExists(link), "no row \(row)")
        app.bringIntoView(link)
        app.tapButton(row)
        let choice = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH %@ AND label BEGINSWITH %@", prefix, option
        )).firstMatch
        XCTAssertTrue(app.scrollUntilExists(choice), "no \(option) in \(row)")
        app.bringIntoView(choice)
        choice.tap()
        XCTAssertTrue(app.buttons["languageRegion.saveButton"].waitToExist(timeout: 5), "back from \(row)")
    }

    private func check(
        _ identifier: String, title: String, in app: XCUIApplication, named name: String,
        file: StaticString = #filePath, line: UInt = #line
    ) {
        let row = app.buttons[identifier]
        guard app.scrollUntilExists(row) else {
            XCTFail("no row \(identifier)", file: file, line: line)
            return
        }
        app.bringIntoView(row)
        waitUntilStill(row)
        let shot = keepScreenshot(app, named: "languageRegion-ptBR-\(name)")
        keepScreenshot(of: row, named: "languageRegion-ptBR-\(name)-row")
        let screen = app.windows.firstMatch.frame
        // The card's whole width at the element's height: the time zone menu's element is only its value (run 2 read
        // 159 pt of it), while the title sits beside it on the same card.
        let card = CGRect(x: screen.minX + 20, y: row.frame.minY, width: screen.width - 40, height: row.frame.height)
        let words = ScreenText.words(in: card, of: shot, screenWidth: screen.width, languages: ["pt-BR"])
        let reading = ChoiceRowReading(words: words, title: title, label: row.label, rowFrame: card)
        let note = "\(name) ('\(row.label)'): \(reading)"
        keepNote(note, named: "languageRegion-ptBR-\(name)-measures")
        XCTAssertTrue(row.frame.minX >= screen.minX && row.frame.maxX <= screen.maxX, "\(note)", file: file, line: line)
        XCTAssertTrue(reading.missing.isEmpty, "\(name): words not on screen: \(note)", file: file, line: line)
        XCTAssertTrue(reading.followsTheRule, "\(name): one line each when they fit, value under when not: \(note)",
                      file: file, line: line)
    }
}
