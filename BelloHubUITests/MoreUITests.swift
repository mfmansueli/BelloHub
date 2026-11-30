//
//  MoreUITests.swift
//  BelloHubUITests
//

import XCTest

/// The More tab: her client tags (add, rename, delete) and Ficha e atendimento (switch fields off, add one of her own,
/// trim a field's answers in the one editor), with the live numbers under the rows of More following her changes.
/// Stage S4, screens 2.5, 6.12 and 6.13; D130.
@MainActor
final class MoreUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// SET-25 and SET-19: the clients section opens the import, and Integrations' Instagram bio link opens Share your
    /// link (where the bio text is), not the booking page above it. D83: no row that does nothing on the way (Other
    /// booking apps, Google Calendar, AI settings).
    func testImportRowAndInstagramLink() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        app.tab(4).tap()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["more.importRow"]))
        app.tapButton("more.importRow")
        XCTAssertTrue(app.staticTexts["importClients.sources.intro"].waitToExist(timeout: 5), "the import opens")
        XCTAssertFalse(app.element("importClients.source.others").exists, "no Other booking apps row")
        app.tapButton("importClients.cancelButton")
        XCTAssertTrue(app.buttons["more.importRow"].waitToExist(timeout: 5))

        XCTAssertTrue(app.scrollUntilExists(app.buttons["more.helpRow"]))
        XCTAssertFalse(app.element("more.aiSettingsRow").exists, "no AI settings row until the assistant ships")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["more.integrationsRow"]))
        app.tapButton("more.integrationsRow")
        XCTAssertTrue(app.switches["integrations.appleSwitch"].waitToExist(timeout: 5))
        XCTAssertFalse(app.element("integrations.googleRow").exists, "no Google Calendar row until it is built")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["integrations.instagramRow"]))
        app.tapButton("integrations.instagramRow")
        XCTAssertTrue(app.textFields["shareLink.addressField"].waitToExist(timeout: 8), "Share your link opens")
    }

    func testManagingTagsAndRecordFields() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        app.tab(4).tap()

        // The rows show where she stands: the setup left two tags and all eight esthetician fields on.
        XCTAssertTrue(app.buttons["more.tagsRow"].waitToExist(timeout: 5))
        XCTAssertTrue(app.buttons["more.tagsRow"].label.contains("2 tags"), app.buttons["more.tagsRow"].label)
        XCTAssertTrue(
            app.buttons["more.recordFieldsRow"].label.contains("8 at visits"), app.buttons["more.recordFieldsRow"].label
        )

        // Tags: add one, rename it, delete it.
        app.tapButton("more.tagsRow")
        app.tapButton("tags.newButton")
        app.type("Bridal", intoField: "tagEditor.nameField")
        app.tapButton("tagEditor.saveButton")
        XCTAssertTrue(tagRow(named: "Bridal", in: app).waitToExist(timeout: 5))

        tagRow(named: "Bridal", in: app).tap()
        replaceText(in: "tagEditor.nameField", with: "Bride", app: app)
        app.tapButton("tagEditor.saveButton")
        XCTAssertTrue(tagRow(named: "Bride", in: app).waitToExist(timeout: 5))
        XCTAssertFalse(tagRow(named: "Bridal", in: app).exists)

        tagRow(named: "Bride", in: app).tap()
        XCTAssertTrue(app.element("tagEditor.moreButton").waitToExist(timeout: 5), "More options")
        app.element("tagEditor.moreButton").tap()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["tagEditor.deleteButton"]), "Delete sits under More options")
        app.tapButton("tagEditor.deleteButton")
        app.tapButton("tags.deleteConfirmButton")
        XCTAssertTrue(waitForNonExistence(tagRow(named: "Bride", in: app)))
        XCTAssertTrue(tagRow(named: "Sensitive Skin", in: app).exists, "the other tags are untouched")

        // Back on More the count is what it was before.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["more.tagsRow"].waitToExist(timeout: 5))
        XCTAssertTrue(app.buttons["more.tagsRow"].label.contains("2 tags"), app.buttons["more.tagsRow"].label)

        // Ficha e atendimento (D130): on the Visit tab, switch two fields off with a leading swipe, add one of hers.
        app.tapButton("more.recordFieldsRow")
        openVisitTab(app)
        for key in ["skinCondition", "areas"] {
            let row = app.buttons["recordTemplate.field.esthetician.\(key)"]
            XCTAssertTrue(app.scrollUntilExists(row), key)
            row.swipeRight()
            app.tapButton("recordTemplate.switchAction.esthetician.\(key)")
        }
        XCTAssertTrue(app.scrollUntilExists(app.buttons["recordTemplate.addFieldButton"]))
        app.tapButton("recordTemplate.addFieldButton")
        app.type("Mood", intoField: "fieldEditor.nameField")
        app.tapButton("fieldEditor.kind.text")
        app.tapButton("fieldEditor.saveButton")
        XCTAssertTrue(app.scrollUntilExists(customField(named: "Mood", in: app)))

        // Everything was saved as she went: More now counts seven visit fields in use (six of the catalog and hers).
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["more.recordFieldsRow"].waitToExist(timeout: 5))
        XCTAssertTrue(
            app.buttons["more.recordFieldsRow"].label.contains("7 at visits"), app.buttons["more.recordFieldsRow"].label
        )
    }

    /// SET-23 and SET-14 in the one field editor (D130): a catalog field's answers are trimmed in its list, and an
    /// editor with changes asks before Cancel drops them.
    func testTrimmingAnswersAndCancellingAnEditorWithChanges() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        app.tab(4).tap()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["more.recordFieldsRow"]))
        app.tapButton("more.recordFieldsRow")
        openVisitTab(app)

        let field = app.buttons["recordTemplate.field.esthetician.skinCondition"]
        XCTAssertTrue(app.scrollUntilExists(field))
        field.tap()
        XCTAssertTrue(app.element("fieldEditor.catalogName").waitToExist(timeout: 5), "a catalog field's name")
        let first = app.textFields["fieldEditor.answer.0"]
        XCTAssertTrue(first.waitToExist(timeout: 5), "the profession's answers are listed")
        let removed = (first.value as? String) ?? ""
        app.tapButton("fieldEditor.answer.0.delete")
        app.tapButton("fieldEditor.saveButton")
        XCTAssertTrue(app.textFields["fieldEditor.answer.0"].waitToVanish(timeout: 5))

        // Opened again, the removed answer stays removed and the profession's answers can come back.
        field.tap()
        XCTAssertTrue(app.textFields["fieldEditor.answer.0"].waitToExist(timeout: 5))
        XCTAssertNotEqual(app.textFields["fieldEditor.answer.0"].value as? String, removed)
        XCTAssertTrue(app.element("fieldEditor.moreButton").waitToExist(timeout: 5), "More options")
        app.element("fieldEditor.moreButton").tap()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["recordTemplate.answers.restore"]), "under More options")
        // Restoring saves at once and closes the editor.
        app.tapButton("recordTemplate.answers.restore")
        XCTAssertTrue(app.textFields["fieldEditor.answer.0"].waitToVanish(timeout: 5))

        // A new field with a name typed asks before Cancel drops it.
        XCTAssertTrue(app.scrollUntilExists(app.buttons["recordTemplate.addFieldButton"]))
        app.tapButton("recordTemplate.addFieldButton")
        app.type("Mood", intoField: "fieldEditor.nameField")
        app.tapButton("fieldEditor.cancelButton")
        XCTAssertTrue(app.buttons["fieldEditor.discardButton"].waitToExist(timeout: 5), "asks before dropping")
        app.tapButton("fieldEditor.discardButton")
        XCTAssertTrue(waitForNonExistence(app.textFields["fieldEditor.nameField"]))
        XCTAssertFalse(customField(named: "Mood", in: app).exists, "nothing was saved")
    }

    // MARK: - Helpers

    /// "Atendimento", the second half of Ficha e atendimento (the first is the client record).
    private func openVisitTab(_ app: XCUIApplication) {
        let tabs = app.segmentedControls["recordTemplate.tabs"]
        XCTAssertTrue(tabs.waitToExist(timeout: 5), "the two tabs")
        tabs.buttons.element(boundBy: 1).tap()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["recordTemplate.addFieldButton"]), "the Visit tab")
    }

    /// The row of a tag by the name it reads. The identifier carries the tag's id, so the test finds the family of
    /// rows by prefix and the one it wants by its label.
    private func tagRow(named name: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'tags.row.' AND label CONTAINS %@", name))
            .firstMatch
    }

    private func customField(named name: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(
            NSPredicate(format: "identifier BEGINSWITH 'recordTemplate.field.custom-' AND label CONTAINS %@", name)
        ).firstMatch
    }

    /// Clears a text field and types in its place: taps it, deletes what it holds, types the new text.
    private func replaceText(in identifier: String, with text: String, app: XCUIApplication) {
        let field = app.textFields[identifier]
        XCTAssertTrue(field.waitToExist(timeout: 5), "no field \(identifier)")
        field.tap()
        let current = (field.value as? String) ?? ""
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count) + text)
    }

    private func waitForNonExistence(_ element: XCUIElement, timeout: TimeInterval = 5) -> Bool {
        element.waitToVanish(timeout: timeout)
    }
}
