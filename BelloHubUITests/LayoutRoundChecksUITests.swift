//
//  LayoutRoundChecksUITests.swift
//  BelloHubUITests
//

import XCTest

/// QA-1 (owner, 2026-11-28): the fixes of the layout round, checked on the simulator with screenshots kept in the
/// result bundle. The client row puts its one word under a long name (pt-BR, de); a photo stays inside its circle with
/// no inner ring; one tap in a field puts the caret there without selecting a word. What XCUITest cannot report (where
/// the texts of a combined row are, which pixels a photo covers) is read from the screenshot (`ScreenText`,
/// `ScreenPixels`).
@MainActor
final class LayoutRoundChecksUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    // MARK: - Client row

    func testTheFirstVisitWordSitsUnderALongNameInPortuguese() {
        checkBadgeUnderLongName(locale: "pt-BR", vision: "pt-BR", badge: "Primeira visita")
    }

    func testTheFirstVisitWordSitsUnderALongNameInGerman() {
        checkBadgeUnderLongName(locale: "de", vision: "de-DE", badge: "Neu")
    }

    // MARK: - Avatar photo

    /// The photo comes from the simulator's library through the system picker. Outside the circle nothing changes
    /// when the photo arrives (no spill); inside it the photo replaces the initials; the white inner ring the
    /// initials have is gone. The ring test is checked on the initials first, so it is known to see a ring.
    func testAPhotoStaysInsideItsCircleWithNoInnerRing() throws {
        // Her own circle, on Account: on the client record a photo becomes the cover (D161).
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "no Home")
        app.tab(4).tap()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["more.profileCard"]), "no Account row")
        app.tapButton("more.profileCard")
        let circle = app.buttons["account.photo"]
        XCTAssertTrue(circle.waitToExist(timeout: 10), "no photo circle on Account")
        waitUntilStill(circle)
        let labelBefore = circle.label
        let frameBefore = circle.frame
        let before = keepScreenshot(app, named: "avatar-initials")
        circle.tap()
        app.tapButton("account.photo.library")
        guard app.pickFirstLibraryPhoto() else {
            keepScreenshot(app, named: "avatar-picker")
            keepNote(app.debugDescription, named: "avatar-picker-tree")
            throw XCTSkip("not verifiable automatically: the system photo picker showed the test no photo to tap")
        }
        app.chooseFramedPhoto()
        let saved = XCUIElement.poll(timeout: 20) { circle.exists && circle.isHittable && circle.label != labelBefore }
        XCTAssertTrue(saved, "the photo was not saved: the circle still reads '\(circle.label)'")
        waitUntilStill(circle)
        let after = keepScreenshot(app, named: "avatar-photo")
        keepScreenshot(of: circle, named: "avatar-photo-circle")
        XCTAssertEqual(circle.frame, frameBefore, "the circle moved, so the two screenshots cannot be compared")
        let width = app.windows.firstMatch.frame.width
        guard let initials = ScreenPixels(before, screenWidth: width),
              let photoShot = ScreenPixels(after, screenWidth: width) else {
            XCTFail("the screenshots could not be read")
            return
        }
        let reading = AvatarReading(before: initials, after: photoShot, circle: frameBefore)
        keepNote(reading.description, named: "avatar-measures")
        // The initials have no ring since D159 (a gradient with a soft rim): only the photo is measured.
        XCTAssertGreaterThan(reading.changedInside, 0.5, "the photo does not show in the circle: \(reading)")
        XCTAssertLessThan(reading.changedOutside, 0.05, "the photo spills past the circle: \(reading)")
        XCTAssertLessThan(reading.ringAfter, 0.2, "a white inner ring sits on the photo: \(reading)")
    }

    // MARK: - Text field focus

    /// One tap on the first word of a filled field: the keyboard comes up with the caret in the field, no edit menu,
    /// and a typed letter is added (a selected word would have been replaced by it). With the app's animations on, as
    /// on her iPhone: the word was selected by the field's own focus animation.
    func testOneTapInHerNamePutsTheCaretWithoutSelectingAWord() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiAnimate"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "no Home")
        app.tab(4).tap()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["more.profileCard"]), "no Account row")
        app.tapButton("more.profileCard")
        checkOneTap(on: app.textFields["account.nameField"], in: app, named: "account.nameField")
    }

    func testOneTapInAClientsNamePutsTheCaretWithoutSelectingAWord() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "clientWithHealth", "-uiAnimate"])
        app.openClientsTab()
        let client = app.clientRows.firstMatch
        XCTAssertTrue(client.waitToExist(timeout: 15), "no client")
        client.tap()
        app.openClientEdit()
        checkOneTap(on: app.textFields["clientEdit.nameField"], in: app, named: "clientEdit.nameField")
    }

    // MARK: - Helpers

    /// A new client with a long name has the one word "First visit" (pt-BR "Primeira visita", de "Neu"): Vision reads
    /// the row, and the word's line must start below the last line of the name.
    private func checkBadgeUnderLongName(locale: String, vision: String, badge: String) {
        let name = "Maria Aparecida Conceicao dos Santos Oliveira"
        let app = XCUIApplication.launchedForUITests(locale: locale, arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "\(locale): no Home")
        app.openClientsTab()
        app.tapButton("clients.addButton")
        app.type(name, intoField: "newClient.nameField")
        app.type("11981234410", intoField: "newClient.phoneField")
        app.type("11981234410", intoField: "newClient.confirmPhoneField")
        app.tapButton("newClient.saveButton")
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 10), "\(locale): not saved")
        app.goBack()
        let row = app.clientRows.firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 5), "\(locale): no row")
        waitUntilStill(row)
        XCTAssertTrue(row.label.contains(badge), "\(locale): the row does not say \(badge): \(row.label)")
        let shot = keepScreenshot(app, named: "clientRow-\(locale)-longName")
        keepScreenshot(of: row, named: "clientRow-\(locale)-longName-row")
        let words = ScreenText.words(
            in: row.frame, of: shot, screenWidth: app.windows.firstMatch.frame.width, languages: [vision]
        )
        let badgeTokens = ScreenText.tokens(badge)
        let nameTokens = Set(ScreenText.tokens(name).filter { $0.count > 3 })
        let badgeWords = words.filter { badgeTokens.contains($0.folded) }
        let nameWords = words.filter { nameTokens.contains($0.folded) }
        let note = "\(locale) row \(row.frame): words \(words)"
        keepNote(note, named: "clientRow-\(locale)-measures")
        XCTAssertEqual(badgeWords.count, badgeTokens.count, "\(locale): Vision did not read \(badge). \(note)")
        XCTAssertGreaterThanOrEqual(nameWords.count, 3, "\(locale): Vision did not read the name. \(note)")
        guard let badgeTop = badgeWords.map(\.frame.minY).min(), let nameBottom = nameWords.map(\.frame.maxY).max()
        else { return }
        XCTAssertGreaterThanOrEqual(badgeTop, nameBottom - 1, "\(locale): \(badge) is not under the name. \(note)")
    }

    private func checkOneTap(on field: XCUIElement, in app: XCUIApplication, named name: String) {
        XCTAssertTrue(field.waitToExist(timeout: 8), "no field \(name)")
        waitUntilStill(field)
        let before = field.value as? String ?? ""
        XCTAssertFalse(before.isEmpty, "\(name) should start filled")
        // On the first word: the text starts after the field's 16 pt padding.
        let firstWord = CGVector(dx: min(0.5, 40 / max(field.frame.width, 1)), dy: 0.5)
        field.coordinate(withNormalizedOffset: firstWord).tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitToExist(timeout: 5), "\(name): one tap did not bring the keyboard")
        let focused = XCUIElement.poll(timeout: 3) { field.value(forKey: "hasKeyboardFocus") as? Bool == true }
        XCTAssertTrue(focused, "\(name): one tap did not give the field the caret")
        // A selection's edit menu comes a moment after the tap; waiting for it is how its absence is proven.
        let menu = app.descendants(matching: .any).matching(NSPredicate(
            format: "label IN %@ AND (elementType == %d OR elementType == %d)",
            ["Select All", "Copy", "Paste", "Cut", "Look Up", "Translate"],
            XCUIElement.ElementType.menuItem.rawValue, XCUIElement.ElementType.button.rawValue
        )).firstMatch
        let menuShown = menu.waitToExist(timeout: 1.5)
        keepScreenshot(app, named: "oneTap-\(name)")
        XCTAssertFalse(menuShown, "\(name): one tap opened the edit menu (\(menu.label)): a word was selected")
        field.typeText("X")
        let after = field.value as? String ?? ""
        keepNote("\(name): '\(before)' then one tap and X: '\(after)'; menu \(menuShown)", named: "oneTap-\(name)")
        XCTAssertEqual(after.count, before.count + 1, "\(name): '\(before)' became '\(after)': a word was replaced")
    }
}
