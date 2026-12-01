//
//  SegmentedChoiceUITests.swift
//  BelloHubUITests
//

import XCTest

/// SEG-1 (owner, 2026-11-28: no word may be cut, squeezed or broken anywhere, in any language). A segmented choice
/// shows its segments only while every word fits whole; otherwise its options take two rows (SEG-2, D124), and only
/// words too long even for that give the menu row, at the default text size too ("Wochen…", "Seman…" were cut).
/// In German and Portuguese: Calendar's Day and Week, the client record's sections and Language and region's week
/// start and clock, each read back from the screenshot (`ScreenText`) so a word cut to
/// "…" fails; then the business time zone in Portuguese, Italian and German, named in that language (the city read
/// in English: "Horário da Europa Central · Rome", "Sao Paulo"). The screenshots are kept, failing or not.
@MainActor
final class SegmentedChoiceUITests: XCTestCase {
    /// Vision's language for each app language the test runs in.
    private static let visionLanguages = ["de": "de-DE", "pt-BR": "pt-BR", "it": "it-IT"]

    override func setUp() async throws {
        // Every control is read, even after one fails.
        continueAfterFailure = true
    }

    func testSegmentedChoicesKeepEveryWordWholeInGermanAndPortuguese() {
        for locale in ["de", "pt-BR"] {
            let app = XCUIApplication.launchedForUITests(
                locale: locale, arguments: ["-uiSeed", "clientWithHealth", "-uiRecords"]
            )
            XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 15), "\(locale): no Home")

            app.openCalendarTab()
            check("calendar.modePicker", in: app, locale: locale, named: "calendar-day")
            app.chooseSegment("calendar.modePicker", index: 1)
            XCTAssertTrue(app.element("calendar.week.dayViewButton").waitToExist(timeout: 8), "\(locale): no week")
            check("calendar.modePicker", in: app, locale: locale, named: "calendar-week")
            app.chooseSegment("calendar.modePicker", index: 0)

            openRecord(app)
            check("clientRecord.sections", in: app, locale: locale, named: "record-sections")
            app.showRecordSection(1)
            check("clientRecord.sections", in: app, locale: locale, named: "record-sections-photos")
            app.showRecordSection(0)

            openLanguageAndRegion(app)
            check("languageRegion.weekStartPicker", in: app, locale: locale, named: "week-start")
            check("languageRegion.clockPicker", in: app, locale: locale, named: "clock")
            app.terminate()
        }
    }

    func testTheBusinessTimeZoneReadsInHerLanguage() {
        let cases = [
            ZoneCase(locale: "pt-BR", italy: "Itália", central: "Horário da Europa Central"),
            ZoneCase(locale: "it", italy: "Italia", central: "Ora dell’Europa centrale"),
            ZoneCase(locale: "de", italy: "Italien", central: "Mitteleuropäische Zeit")
        ]
        for zoneCase in cases {
            let locale = zoneCase.locale
            let app = XCUIApplication.launchedForUITests(locale: locale, arguments: ["-uiSeed", "onboarded"])
            XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 15), "\(locale): no Home")
            openLanguageAndRegion(app)
            let zone = app.buttons["languageRegion.timeZoneMenu"]
            XCTAssertTrue(app.scrollUntilExists(zone), "\(locale): no time zone row")
            app.bringIntoView(zone)
            waitUntilStill(zone)
            keepScreenshot(app, named: "seg-\(locale)-timeZone-brazil")
            // Brazil's zones have four names: none needs a city, so the English "Sao Paulo" is gone.
            XCTAssertFalse(zone.label.contains("Sao Paulo"), "\(locale): \(zone.label)")
            zone.tap()
            let options = app.collectionViews.buttons
            if options.firstMatch.waitToExist(timeout: 5) {
                keepScreenshot(app, named: "seg-\(locale)-timeZone-brazil-options")
                let labels = options.allElementsBoundByIndex.map(\.label)
                keepNote(labels.joined(separator: "\n"), named: "seg-\(locale)-timeZone-brazil-options")
                XCTAssertFalse(labels.contains { $0.contains("Sao Paulo") || $0.contains("_") }, "\(locale): \(labels)")
                options.firstMatch.tap()
            } else {
                // Five zones or more are a pushed list: back to the form.
                keepScreenshot(app, named: "seg-\(locale)-timeZone-brazil-list")
                app.goBack()
            }
            XCTAssertTrue(app.buttons["languageRegion.saveButton"].waitToExist(timeout: 5), "\(locale): back")

            // Her region, Italy (not saved: the test never taps Save): Rome in her language.
            chooseRegion("IT", named: zoneCase.italy, in: app)
            XCTAssertTrue(app.scrollUntilExists(zone), "\(locale): no time zone row for Italy")
            app.bringIntoView(zone)
            waitUntilStill(zone)
            keepScreenshot(app, named: "seg-\(locale)-timeZone-italy")
            keepNote(zone.label, named: "seg-\(locale)-timeZone-italy")
            XCTAssertTrue(zone.label.contains(zoneCase.central), "\(locale): \(zone.label)")
            XCTAssertFalse(zone.label.contains("Rome"), "\(locale): the city in English, \(zone.label)")
            app.terminate()
        }
    }

    // MARK: - Helpers

    /// A language, Italy's name in it, and the name of Rome's zone in it.
    private struct ZoneCase {
        let locale: String
        let italy: String
        let central: String
    }

    /// Reads the choice back from the screenshot: as segments every word is drawn whole (no "…"); as the menu row its
    /// value is drawn whole. Keeps the screenshot, the control's crop and what was read.
    private func check(
        _ identifier: String, in app: XCUIApplication, locale: String, named name: String,
        file: StaticString = #filePath, line: UInt = #line
    ) {
        guard let form = app.segmentedChoiceForm(identifier, timeout: 8) else {
            XCTFail("\(locale): no \(identifier)", file: file, line: line)
            return
        }
        let control: XCUIElement
        let formName: String
        switch form {
        case .segments:
            control = app.segmentedControls[identifier]
            formName = "segments"
        case .grid:
            control = app.segmentGridContainer(identifier)
            formName = "grid"
        case .menu:
            control = app.descendants(matching: .any)["\(identifier).menu"]
            formName = "menu"
        }
        XCTAssertTrue(app.scrollUntilExists(control), "\(locale): \(identifier) off screen", file: file, line: line)
        app.bringIntoView(control)
        waitUntilStill(control)
        let tag = "seg-\(locale)-\(name)-\(formName)"
        let shot = keepScreenshot(app, named: tag)
        keepScreenshot(of: control, named: "\(tag)-control")
        let screen = app.windows.firstMatch.frame
        let words = ScreenText.words(
            in: control.frame, of: shot, screenWidth: screen.width,
            languages: [Self.visionLanguages[locale] ?? locale]
        )
        let read = words.map(\.text).joined(separator: " ")
        let expected: [String]
        switch form {
        case .segments: expected = app.segmentedControls[identifier].buttons.allElementsBoundByIndex.map(\.label)
        // The grid is one element: its value is the chosen option, which the screenshot shows whole.
        case .grid: expected = [app.element(identifier).value as? String ?? ""]
        case .menu: expected = [app.buttons[identifier].firstMatch.label]
        }
        keepNote("\(identifier) as \(form): expected \(expected), read '\(read)'", named: "\(tag)-measures")
        XCTAssertFalse(read.contains("…") || read.contains("..."), "\(tag): a word is cut, '\(read)'",
                       file: file, line: line)
        let readTokens = Set(words.map(\.folded))
        // The menu row's label is its title and value; the screenshot shows at least the value whole.
        let needed: [String]
        switch form {
        case .segments, .grid: needed = expected.flatMap(ScreenText.tokens)
        case .menu: needed = ScreenText.tokens(expected.first?.components(separatedBy: ", ").last ?? "")
        }
        let missing = needed.filter { !readTokens.contains($0) }
        XCTAssertTrue(missing.isEmpty, "\(tag): not drawn whole \(missing), read '\(read)'", file: file, line: line)
    }

    private func openRecord(_ app: XCUIApplication) {
        app.openClientsTab()
        let row = app.clientRows.firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 15), "no client row")
        row.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 10), "no profile")
    }

    private func openLanguageAndRegion(_ app: XCUIApplication) {
        app.tab(4).tap()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["more.accountRow"]), "no Account row")
        app.tapButton("more.accountRow")
        let row = app.buttons["account.languageRegionRow"]
        XCTAssertTrue(app.scrollUntilExists(row), "no Language and region row")
        app.bringIntoView(row)
        app.tapButton("account.languageRegionRow")
        XCTAssertTrue(app.buttons["languageRegion.saveButton"].waitToExist(timeout: 8), "Language and region")
    }

    private func chooseRegion(_ code: String, named name: String, in app: XCUIApplication) {
        let link = app.buttons["languageRegion.regionRow"]
        XCTAssertTrue(app.scrollUntilExists(link), "no region row")
        app.bringIntoView(link)
        app.tapButton("languageRegion.regionRow")
        let byCode = app.buttons["languageRegion.region.\(code)"]
        let byName = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'languageRegion.region.' AND label BEGINSWITH %@", name
        )).firstMatch
        let choice = byCode.waitToExist(timeout: 3) ? byCode : byName
        XCTAssertTrue(app.scrollUntilExists(choice), "no \(name)")
        app.bringIntoView(choice)
        choice.tap()
        XCTAssertTrue(app.buttons["languageRegion.saveButton"].waitToExist(timeout: 5), "back from the regions")
    }
}
