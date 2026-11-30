//
//  PagePhotoUITests.swift
//  BelloHubUITests
//

import XCTest

/// QA-1 item 7 (WEB-1, D109; owner, 2026-11-28), in Portuguese and dark mode: the booking page settings have "Your
/// photo" with the switch "Show my photo on my booking page", on by default and never clipped; Account says "This photo
/// also shows on your booking page" only when she has a photo and the switch is on.
@MainActor
final class PagePhotoUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testThePhotoSwitchIsOnByDefaultAndShowsWhole() {
        let app = launched()
        openMore(app, row: "more.bookingPageRow")
        let toggle = app.switches["bookingSettings.photoSwitch"]
        XCTAssertTrue(app.scrollUntilExists(toggle), "no photo switch on the booking page settings")
        app.bringIntoView(toggle)
        waitUntilStill(toggle)
        XCTAssertEqual(toggle.value as? String, "1", "the photo switch should start on")
        XCTAssertTrue(app.staticTexts["Sua foto"].exists, "no section Sua foto")
        let shot = keepScreenshot(app, named: "pagePhoto-ptBR-dark-switch")
        keepScreenshot(of: toggle, named: "pagePhoto-ptBR-dark-switch-row")
        let screen = app.windows.firstMatch.frame
        let words = ScreenText.words(in: toggle.frame, of: shot, screenWidth: screen.width, languages: ["pt-BR"])
        let expected = ScreenText.tokens("Mostrar minha foto na página de agendamento")
            + ScreenText.tokens("Os clientes veem sua foto de perfil. Sem foto, veem suas iniciais.")
        var pool = words.map(\.folded)
        let missing = expected.filter { token in
            guard let index = pool.firstIndex(of: token) else { return true }
            pool.remove(at: index)
            return false
        }
        let value = String(describing: toggle.value)
        let note = "switch row \(toggle.frame) value \(value): words \(words); missing \(missing)"
        keepNote(note, named: "pagePhoto-ptBR-dark-switch-measures")
        XCTAssertTrue(toggle.frame.minX >= screen.minX && toggle.frame.maxX <= screen.maxX, note)
        XCTAssertTrue(missing.isEmpty, "words of the switch row not on screen: \(note)")
    }

    func testAccountSaysThePhotoIsOnThePageOnlyWithAPhotoAndTheSwitchOn() throws {
        let app = launched()
        openMore(app, row: "more.accountRow")
        let note = app.element("account.photoOnPageNote")
        let circle = app.buttons["account.photo"]
        XCTAssertTrue(circle.waitToExist(timeout: 8), "no photo circle on Account")
        XCTAssertFalse(note.waitToExist(timeout: 2), "no photo yet, but Account says it is on the page")
        keepScreenshot(app, named: "pagePhoto-account-noPhoto")

        let labelBefore = circle.label
        circle.tap()
        app.tapButton("account.photo.library")
        guard app.pickFirstLibraryPhoto() else {
            keepScreenshot(app, named: "pagePhoto-account-picker")
            throw XCTSkip("not verifiable automatically: the system photo picker showed the test no photo to tap")
        }
        app.chooseFramedPhoto()
        let saved = XCUIElement.poll(timeout: 20) { circle.exists && circle.isHittable && circle.label != labelBefore }
        XCTAssertTrue(saved, "the photo was not saved: the circle reads '\(circle.label)'")
        XCTAssertTrue(note.waitToExist(timeout: 10), "a photo and the switch on, but no line on Account")
        app.bringIntoView(note)
        XCTAssertGreaterThanOrEqual(note.frame.minY, circle.frame.maxY - 1, "the line is not under the circle")
        keepScreenshot(app, named: "pagePhoto-account-photo-switchOn")

        app.goBack()
        openSettingsRow(app, "more.bookingPageRow")
        XCTAssertTrue(app.scrollUntilExists(app.switches["bookingSettings.photoSwitch"]), "no photo switch")
        app.flipSwitch("bookingSettings.photoSwitch")
        XCTAssertEqual(app.switches["bookingSettings.photoSwitch"].value as? String, "0", "the switch did not turn off")
        keepScreenshot(app, named: "pagePhoto-settings-switchOff")
        app.goBack()
        openSettingsRow(app, "more.accountRow")
        XCTAssertTrue(circle.waitToExist(timeout: 8), "Account did not open again")
        XCTAssertTrue(note.waitToVanish(timeout: 5), "the switch is off, but Account still says it is on the page")
        keepScreenshot(app, named: "pagePhoto-account-photo-switchOff")
    }

    // MARK: - Helpers

    private func launched() -> XCUIApplication {
        XCUIApplication.launchedForUITests(locale: "pt-BR", arguments: ["-uiSeed", "onboarded", "-uiDark"])
    }

    private func openMore(_ app: XCUIApplication, row identifier: String) {
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "no Home")
        app.tab(4).tap()
        openSettingsRow(app, identifier)
    }

    /// From the More list: brings the row into view and opens it.
    private func openSettingsRow(_ app: XCUIApplication, _ identifier: String) {
        let row = app.buttons[identifier]
        XCTAssertTrue(app.scrollUntilExists(row), "no row \(identifier)")
        app.bringIntoView(row)
        app.tapButton(identifier)
    }
}
