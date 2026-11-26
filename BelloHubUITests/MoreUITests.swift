//
//  MoreUITests.swift
//  BelloHubUITests
//

import XCTest

/// The More tab: her client tags (add, rename, delete) and her record fields (switch some off, add one of her own),
/// with the live numbers under the rows of More following her changes. Stage S4, screens 2.5, 6.12 and 6.13.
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
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 5))
        app.tab(4).tap()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["more.importRow"]))
        app.tapButton("more.importRow")
        XCTAssertTrue(app.staticTexts["importClients.sources.title"].waitForExistence(timeout: 5), "the import opens")
        XCTAssertFalse(app.element("importClients.source.others").exists, "no Other booking apps row")
        app.tapButton("importClients.cancelButton")
        XCTAssertTrue(app.buttons["more.importRow"].waitForExistence(timeout: 5))

        XCTAssertTrue(app.scrollUntilExists(app.buttons["more.helpRow"]))
        XCTAssertFalse(app.element("more.aiSettingsRow").exists, "no AI settings row until the assistant ships")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["more.integrationsRow"]))
        app.tapButton("more.integrationsRow")
        XCTAssertTrue(app.switches["integrations.appleSwitch"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.element("integrations.googleRow").exists, "no Google Calendar row until it is built")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["integrations.instagramRow"]))
        app.tapButton("integrations.instagramRow")
        XCTAssertTrue(app.textFields["shareLink.addressField"].waitForExistence(timeout: 8), "Share your link opens")
    }

    func testManagingTagsAndRecordFields() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 5))
        app.tab(4).tap()

        // The rows show where she stands: the setup left two tags and all eight esthetician fields on.
        XCTAssertTrue(app.buttons["more.tagsRow"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["more.tagsRow"].label.contains("2 tags"), app.buttons["more.tagsRow"].label)
        XCTAssertTrue(
            app.buttons["more.recordFieldsRow"].label.contains("8 fields on"), app.buttons["more.recordFieldsRow"].label
        )

        // Tags: add one, rename it, delete it.
        app.tapButton("more.tagsRow")
        app.tapButton("tags.newButton")
        app.type("Bridal", intoField: "tagEditor.nameField")
        app.tapButton("tagEditor.saveButton")
        XCTAssertTrue(tagRow(named: "Bridal", in: app).waitForExistence(timeout: 5))

        tagRow(named: "Bridal", in: app).tap()
        replaceText(in: "tagEditor.nameField", with: "Bride", app: app)
        app.tapButton("tagEditor.saveButton")
        XCTAssertTrue(tagRow(named: "Bride", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(tagRow(named: "Bridal", in: app).exists)

        tagRow(named: "Bride", in: app).tap()
        app.tapButton("tagEditor.deleteButton")
        app.tapButton("tags.deleteConfirmButton")
        XCTAssertTrue(waitForNonExistence(tagRow(named: "Bride", in: app)))
        XCTAssertTrue(tagRow(named: "Sensitive Skin", in: app).exists, "the other tags are untouched")

        // Back on More the count is what it was before.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["more.tagsRow"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["more.tagsRow"].label.contains("2 tags"), app.buttons["more.tagsRow"].label)

        // Record fields: switch two fields off, add one of her own.
        app.tapButton("more.recordFieldsRow")
        for key in ["skinCondition", "areas"] {
            let toggle = app.switches["recordTemplate.field.esthetician.\(key)"]
            XCTAssertTrue(toggle.waitForExistence(timeout: 5), key)
            XCTAssertEqual(toggle.value as? String, "1")
            flip(toggle)
            XCTAssertEqual(toggle.value as? String, "0", "\(key) is switched off at once")
        }
        app.tapButton("recordTemplate.addFieldButton")
        app.type("Mood", intoField: "fieldEditor.nameField")
        app.tapButton("fieldEditor.saveButton")
        XCTAssertTrue(customField(named: "Mood", in: app).waitForExistence(timeout: 5))

        // Everything was saved as she went: More now says seven fields are on (six of the catalog and her own).
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["more.recordFieldsRow"].waitForExistence(timeout: 5))
        XCTAssertTrue(
            app.buttons["more.recordFieldsRow"].label.contains("7 fields on"), app.buttons["more.recordFieldsRow"].label
        )
    }

    /// SET-23 and SET-14: a catalog field's quick answers can be trimmed, and an editor with changes asks before Cancel
    /// drops them.
    func testTrimmingQuickAnswersAndCancellingAnEditorWithChanges() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 5))
        app.tab(4).tap()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["more.recordFieldsRow"]))
        app.tapButton("more.recordFieldsRow")

        let field = app.switches["recordTemplate.field.esthetician.skinCondition"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.swipeLeft()
        app.tapButton("recordTemplate.answers.action.esthetician.skinCondition")
        let oily = app.element("recordTemplate.answers.row.Oily")
        XCTAssertTrue(oily.waitForExistence(timeout: 5), "the profession's answers")
        oily.swipeLeft()
        app.buttons.matching(NSPredicate(format: "label == 'Delete'")).firstMatch.tap()
        XCTAssertTrue(waitForNonExistence(oily))
        app.tapButton("recordTemplate.answers.save")

        // Opened again, the removed answer stays removed and the suggested ones can come back.
        field.swipeLeft()
        app.tapButton("recordTemplate.answers.action.esthetician.skinCondition")
        XCTAssertTrue(app.element("recordTemplate.answers.row.Dry").waitForExistence(timeout: 5))
        XCTAssertFalse(app.element("recordTemplate.answers.row.Oily").exists)
        XCTAssertTrue(app.scrollUntilExists(app.buttons["recordTemplate.answers.restore"]), "below the answers")
        app.tapButton("recordTemplate.answers.restore")

        // A new field with a name typed asks before Cancel drops it; Keep editing keeps the words.
        app.tapButton("recordTemplate.addFieldButton")
        app.type("Mood", intoField: "fieldEditor.nameField")
        app.tapButton("fieldEditor.cancelButton")
        XCTAssertTrue(app.buttons["fieldEditor.discardButton"].waitForExistence(timeout: 5), "asks before dropping")
        app.tapButton("fieldEditor.discardButton")
        XCTAssertTrue(waitForNonExistence(app.textFields["fieldEditor.nameField"]))
        XCTAssertFalse(customField(named: "Mood", in: app).exists, "nothing was saved")
    }

    // MARK: - Helpers

    /// The row of a tag by the name it reads. The identifier carries the tag's id, so the test finds the family of
    /// rows by prefix and the one it wants by its label.
    private func tagRow(named name: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'tags.row.' AND label CONTAINS %@", name))
            .firstMatch
    }

    private func customField(named name: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(
            NSPredicate(format: "identifier BEGINSWITH 'recordTemplate.custom.edit.' AND label CONTAINS %@", name)
        ).firstMatch
    }

    /// Taps the switch of a row. A switch in a list row reports the whole row as its frame and its center is the
    /// label, so the tap goes to the trailing edge where the control is (the test runs in a left-to-right language).
    private func flip(_ toggle: XCUIElement) {
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
    }

    /// Clears a text field and types in its place: taps it, deletes what it holds, types the new text.
    private func replaceText(in identifier: String, with text: String, app: XCUIApplication) {
        let field = app.textFields[identifier]
        XCTAssertTrue(field.waitForExistence(timeout: 5), "no field \(identifier)")
        field.tap()
        let current = (field.value as? String) ?? ""
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count) + text)
    }

    private func waitForNonExistence(_ element: XCUIElement, timeout: TimeInterval = 5) -> Bool {
        let gone = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: element)
        return XCTWaiter().wait(for: [gone], timeout: timeout) == .completed
    }
}
