//
//  MoreUITests.swift
//  BelloHubUITests
//

import XCTest

/// The More tab: her client tags (add, rename, delete) and Ficha e atendimento (switch fields off, add one of her own,
/// trim a field's answers in the one editor), each change saved as she makes it.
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
        // iPhone Calendar replaced Integrations (MR-F2, D324): the show switch, and Hide names while it is on.
        XCTAssertTrue(app.scrollUntilExists(app.buttons["more.iPhoneCalendarRow"]))
        app.tapButton("more.iPhoneCalendarRow")
        XCTAssertTrue(app.element("iPhoneCalendar.showSwitch").waitToExist(timeout: 5)
            || app.buttons["iPhoneCalendar.settingsButton"].waitToExist(timeout: 2), "iPhone Calendar opens")
    }

    /// MR-F3, MR-F1, MR-G2 (D325 to D327): Privacy says where her data is (with the sealed mailbox), and Notifications
    /// links to Messages to send, whose settings show the example while the reminder is on.
    func testPrivacyFactsAndNotificationLinks() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiMore", "quiet"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        app.tab(4).tap()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["more.privacyRow"]))
        app.tapButton("more.privacyRow")
        XCTAssertTrue(app.scrollUntilExists(app.element("privacy.where.sealed")), "no sealed mailbox line")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["privacy.namesRow"]), "no door to iPhone Calendar")
        app.goBack()

        XCTAssertTrue(app.scrollUntilExists(app.buttons["more.notificationsRow"]))
        app.tapButton("more.notificationsRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["notificationSettings.remindersLink"]))
        app.tapButton("notificationSettings.remindersLink")
        XCTAssertTrue(app.element("sendQueueSettings.example").waitToExist(timeout: 5), "no example line")
    }

    func testManagingTagsAndRecordFields() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        app.tab(4).tap()

        XCTAssertTrue(app.buttons["more.tagsRow"].waitToExist(timeout: 5))
        XCTAssertTrue(app.buttons["more.recordFieldsRow"].exists)

        // Tags: add one, rename it, delete it.
        app.tapButton("more.tagsRow")
        app.tapButton("tags.newButton")
        app.type("Bridal", intoField: "tagEditor.nameField")
        app.tapButton("tagEditor.saveButton")
        XCTAssertTrue(app.scrollUntilExists(tagRow(named: "Bridal", in: app)))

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

        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["more.tagsRow"].waitToExist(timeout: 5))

        // Ficha e atendimento (D130): on the Visit tab, switch two fields off with a leading swipe, add one of hers.
        app.tapButton("more.recordFieldsRow")
        openVisitTab(app)
        for key in ["skinCondition", "areas"] {
            let row = app.buttons["recordTemplate.field.esthetician.\(key)"]
            XCTAssertTrue(app.scrollUntilExists(row), key)
            row.swipeRight()
            app.tapButton("recordTemplate.switchAction.esthetician.\(key)")
        }
        // Add is in the header of the list, above what was scrolled to.
        XCTAssertTrue(app.scrollUpUntilVisible(app.buttons["recordTemplate.addButton"]))
        app.tapButton("recordTemplate.addButton")
        app.type("Mood", intoField: "fieldEditor.nameField")
        app.tapButton("fieldEditor.kind.text")
        app.tapButton("fieldEditor.saveButton")
        XCTAssertTrue(app.scrollUntilExists(customField(named: "Mood", in: app)))

        // Everything was saved as she went: opened again, her field is there.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.buttons["more.recordFieldsRow"].waitToExist(timeout: 5))
        app.tapButton("more.recordFieldsRow")
        openVisitTab(app)
        XCTAssertTrue(app.scrollUntilExists(customField(named: "Mood", in: app)), "her new field was not saved")
    }

    /// SET-23 and SET-14 in the one field sheet (D130, D292): a catalog field's suggestions are archived in its list
    /// and come back with Restore, and a sheet with changes asks before Cancel drops them.
    func testArchivingASuggestionAndCancellingASheetWithChanges() {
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
        let rows = NSPredicate(format: """
            identifier BEGINSWITH 'fieldEditor.suggestion.' AND NOT identifier CONTAINS '.archive.' \
            AND NOT identifier CONTAINS '.restore.' AND NOT identifier CONTAINS '.delete.'
            """)
        let first = app.buttons.matching(rows).firstMatch
        XCTAssertTrue(app.scrollUntilExists(first), "the profession's suggestions are listed in the sheet")
        let word = String(first.identifier.dropFirst("fieldEditor.suggestion.".count))
        app.scrollAboveBottomBar(first)
        first.swipeLeft()
        app.tapButton("fieldEditor.suggestion.archive.\(word)")
        app.tapButton("fieldEditor.saveButton")
        XCTAssertTrue(app.element("fieldEditor.catalogName").waitToVanish(timeout: 5))

        // Opened again, the archived word waits at the end with Restore, and the profession's words can come back.
        field.tap()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["fieldEditor.suggestion.restore.\(word)"]), "archived last")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["recordTemplate.answers.restore"]), "in the same sheet")
        // Restoring saves at once and closes the sheet.
        app.tapButton("recordTemplate.answers.restore")
        XCTAssertTrue(app.element("fieldEditor.catalogName").waitToVanish(timeout: 5))

        // A new field with a name typed asks before Cancel drops it.
        app.tapButton("recordTemplate.addButton")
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
        app.chooseSegment("recordTemplate.tabs", index: 1)
        XCTAssertTrue(app.scrollUntilExists(app.element("recordTemplate.field.notes")), "the Visit tab")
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
