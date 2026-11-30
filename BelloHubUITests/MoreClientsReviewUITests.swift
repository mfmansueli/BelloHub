//
//  MoreClientsReviewUITests.swift
//  BelloHubUITests
//

import XCTest

/// Not a check: a review tool that saves screenshots of Mais › Clientes as the approved prototype draws it (MORE-1,
/// D130): the section on Mais, Ficha e atendimento (the record half, the visit half and a new field's editor),
/// Respostas salvas (its index, one list and the rename sheet with its before → after), Etiquetas with the tag editor,
/// and Importar clientes; in dark and light. It only runs when a folder is given, so every plan skips it:
/// `TEST_RUNNER_SCREENSHOT_DIR=<folder> TEST_RUNNER_SCREENSHOT_LOCALES=pt-BR,en,de,ar
/// scripts/test.sh only BelloHubUITests/MoreClientsReviewUITests`. `TEST_RUNNER_SCREENSHOT_AX3=1` shoots the same
/// screens at the accessibility size AX3, named with `-ax3`; `TEST_RUNNER_SCREENSHOT_DEVICE` prefixes the names.
@MainActor
final class MoreClientsReviewUITests: XCTestCase {
    private var folder = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    private var environment: [String: String] { ProcessInfo.processInfo.environment }
    private var locales: [String] {
        environment["SCREENSHOT_LOCALES"]?.split(separator: ",").map(String.init) ?? ["en"]
    }

    private var isAX3: Bool { environment["SCREENSHOT_AX3"] == "1" }
    private var device: String { environment["SCREENSHOT_DEVICE"] ?? "iphone" }
    private static let modes = ["dark", "light"]

    override func setUp() async throws {
        continueAfterFailure = true
        guard let path = environment["SCREENSHOT_DIR"], !path.isEmpty else {
            throw XCTSkip("set TEST_RUNNER_SCREENSHOT_DIR to save the review screenshots")
        }
        folder = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    func testRecordAndVisitFields() {
        shoot { app, suffix in shootRecordTemplate(app, suffix) }
    }

    func testSavedAnswers() {
        shoot { app, suffix in shootSavedAnswers(app, suffix) }
    }

    func testSectionTagsAndImport() {
        shoot { app, suffix in
            if app.scrollUntilExists(app.buttons["more.importRow"]) {
                bringToMiddle(app.buttons["more.importRow"], in: app)
                save(app, "more-clients-\(suffix)")
            }
            shootTags(app, suffix)
            if app.scrollUntilExists(app.buttons["more.importRow"]) {
                app.buttons["more.importRow"].tap()
                _ = app.element("importClients.sources.intro").waitToExist(timeout: 5)
                save(app, "import-\(suffix)")
            }
        }
    }

    // MARK: - Helpers

    /// One launch per language and mode, opened on Mais; `screens` takes the shots, named with the mode and language.
    private func shoot(_ screens: (XCUIApplication, String) -> Void) {
        for locale in locales {
            for mode in Self.modes {
                let app = launch(locale, mode)
                _ = app.staticTexts["home.greeting"].waitToExist(timeout: 10)
                app.tab(4).tap()
                screens(app, "\(mode)-\(locale)")
                app.terminate()
            }
        }
    }

    private func shootRecordTemplate(_ app: XCUIApplication, _ suffix: String) {
        guard app.scrollUntilExists(app.buttons["more.recordFieldsRow"]) else { return }
        app.buttons["more.recordFieldsRow"].tap()
        _ = app.segmentedControls["recordTemplate.tabs"].waitToExist(timeout: 5)
        save(app, "record-client-\(suffix)")
        if app.scrollUntilExists(app.buttons["recordTemplate.addClientFieldButton"]) {
            app.buttons["recordTemplate.addClientFieldButton"].tap()
            _ = app.textFields["fieldEditor.nameField"].waitToExist(timeout: 5)
            save(app, "field-editor-\(suffix)")
            if app.buttons["fieldEditor.cancelButton"].waitToExist(timeout: 3) {
                app.buttons["fieldEditor.cancelButton"].tap()
            }
        }
        let tabs = app.segmentedControls["recordTemplate.tabs"]
        if app.scrollUntilExists(tabs) {
            tabs.buttons.element(boundBy: 1).tap()
            _ = app.buttons["recordTemplate.addFieldButton"].waitToExist(timeout: 3)
            save(app, "record-visit-\(suffix)")
        }
        goBack(app)
    }

    private func shootSavedAnswers(_ app: XCUIApplication, _ suffix: String) {
        guard app.scrollUntilExists(app.buttons["more.personalizationRow"]) else { return }
        app.buttons["more.personalizationRow"].tap()
        _ = app.element("savedAnswers.intro").waitToExist(timeout: 5)
        save(app, "saved-answers-\(suffix)")
        let list = app.buttons["savedAnswers.list.saved.technique"]
        if app.scrollUntilExists(list) {
            list.tap()
            let add = app.buttons["savedAnswers.empty.addButton"]
            if add.waitToExist(timeout: 5) {
                add.tap()
                app.type("Niacinamida", intoField: "optionAdd.field")
                app.tapButton("optionAdd.confirm")
            }
            save(app, "saved-list-\(suffix)")
            let option = app.buttons["personalization.option.Niacinamida"]
            if option.waitToExist(timeout: 5) {
                option.tap()
                app.replaceText(inField: "personalization.renameField", with: "Niacinamida 10%")
                _ = app.element("beforeAfter").waitToExist(timeout: 5)
                save(app, "saved-rename-\(suffix)")
                if app.buttons["savedAnswers.edit.cancelButton"].waitToExist(timeout: 3) {
                    app.buttons["savedAnswers.edit.cancelButton"].tap()
                }
                if app.buttons["savedAnswers.edit.discardButton"].waitToExist(timeout: 2) {
                    app.buttons["savedAnswers.edit.discardButton"].firstMatch.tap()
                }
            }
            goBack(app)
        }
        goBack(app)
    }

    private func shootTags(_ app: XCUIApplication, _ suffix: String) {
        guard app.scrollUntilExists(app.buttons["more.tagsRow"]) else { return }
        app.buttons["more.tagsRow"].tap()
        _ = app.element("tags.intro").waitToExist(timeout: 5)
        save(app, "tags-\(suffix)")
        if app.buttons["tags.newButton"].waitToExist(timeout: 3) {
            app.buttons["tags.newButton"].tap()
            _ = app.textFields["tagEditor.nameField"].waitToExist(timeout: 5)
            save(app, "tag-editor-\(suffix)")
            if app.buttons["tagEditor.cancelButton"].waitToExist(timeout: 3) {
                app.buttons["tagEditor.cancelButton"].tap()
            }
        }
        goBack(app)
    }

    /// Drags until `element` sits a little below the middle of the screen, so the rows above it (its section) show:
    /// XCUITest counts a row under the tab bar as on screen, so finding it is not enough for a picture.
    private func bringToMiddle(_ element: XCUIElement, in app: XCUIApplication) {
        let height = app.windows.firstMatch.frame.height
        guard height > 0 else { return }
        for _ in 0..<8 {
            let offset = element.frame.midY - height * 0.6
            if abs(offset) < height * 0.08 { return }
            let move = max(-0.35, min(0.35, offset / height))
            let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.55))
            let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.55 - move))
            start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.4)
        }
    }

    /// The navigation bar's back button, whatever it reads in this language.
    private func goBack(_ app: XCUIApplication) {
        let back = app.navigationBars.buttons.element(boundBy: 0)
        if back.waitToExist(timeout: 3) { back.tap() }
    }

    private func launch(_ locale: String, _ mode: String) -> XCUIApplication {
        let size = isAX3 ? ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"] : []
        return XCUIApplication.launchedForUITests(
            locale: locale, arguments: ["-uiSeed", "onboarded"] + size + (mode == "dark" ? ["-uiDark"] : [])
        )
    }

    private func save(_ app: XCUIApplication, _ name: String) {
        let file = "\(device)-\(name)\(isAX3 ? "-ax3" : "")"
        try? app.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(file).png"))
    }
}
