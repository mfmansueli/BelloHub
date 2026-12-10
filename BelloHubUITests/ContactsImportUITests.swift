//
//  ContactsImportUITests.swift
//  BelloHubUITests
//

import XCTest

/// Clients from the phone's contacts through the real system picker, not the `-uiContacts` fixture: the fixture
/// never shows the picker, which is how the owner's bug of 2026-11-26 slipped through (tapping Done closed the whole
/// import). On the simulator it uses the sample contacts; on a real iPhone it runs on her own signed-in workspace and
/// stops at the choice step, so nothing is saved.
///
/// Privacy on a real iPhone: it never reads a contact's name or number, only counts. The screenshots that would show
/// her contacts (picker, choice) are kept only when the test fails, so a failure can still be looked at.
@MainActor
final class ContactsImportUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testChosenContactsReachTheChoiceAndAreImported() throws {
        #if !targetEnvironment(simulator)
        throw XCTSkip("Simulator only: it creates a new account. On a real iPhone the device test below runs instead.")
        #else
        // A US workspace (en_US), because the sample contacts this test ticks have US numbers; in the Mac's own region
        // they would be skipped as not valid there, which is right for her, not for this test.
        let app = XCUIApplication.launchedForUITests(locale: "en")
        app.createAccount()
        app.completeSetup()
        XCTAssertTrue(app.staticTexts["onboarding.ready.title"].waitToExist(timeout: 5))
        // Ready no longer offers Import (ONB-1): she reaches it from the empty Clients tab.
        app.tapButton("onboarding.ready.continueButton")
        app.openClientsTab()
        app.tapButton("clients.empty.importButton")
        XCTAssertTrue(app.staticTexts["importClients.sources.intro"].waitToExist(timeout: 5))

        // Cancelling the picker keeps the import open, and the picker opens again.
        try openPicker(app)
        cancelPicker(app)
        XCTAssertTrue(
            app.staticTexts["importClients.sources.intro"].waitToExist(timeout: 5), "cancel kept the import"
        )

        try openPicker(app)
        try tickContacts(app, named: Self.contactsWithClientNumbers)
        tapDone(app)
        XCTAssertTrue(app.staticTexts["importClients.choose.title"].waitToExist(timeout: 10),
                      "Done in the picker must lead to the choice step, not close the import")
        XCTAssertEqual(choiceRowCount(app), 2, "the two chosen contacts are offered")
        app.tapButton("importClients.importButton")

        let title = app.staticTexts["importClients.result.title"]
        XCTAssertTrue(title.waitToExist(timeout: 5))
        XCTAssertTrue(title.label.contains("2"), "two registered: \(title.label)")
        #endif
    }

    /// On the owner's iPhone (`scripts/test.sh device "<iPhone>" BelloHubUITests/ContactsImportUITests`): Clients,
    /// Import, Phone contacts, tick one contact, Done, and the choice step shows. Back and Cancel then leave without
    /// importing, so her clients and her free registrations stay as they were.
    func testOnHerIPhoneAChosenContactReachesTheChoice() throws {
        #if targetEnvironment(simulator)
        throw XCTSkip("Real iPhone only.")
        #else
        let app = try launchSignedIn()
        app.openClientsTab()
        app.openImportFromClients()
        XCTAssertTrue(app.staticTexts["importClients.sources.intro"].waitToExist(timeout: 10))
        keep(app, "01 Import sources")

        try openPicker(app)
        cancelPicker(app)
        XCTAssertTrue(
            app.staticTexts["importClients.sources.intro"].waitToExist(timeout: 5), "cancel kept the import"
        )
        keep(app, "02 After cancelling the picker")

        try openPicker(app)
        try tickContacts(app, count: 1)
        tapDone(app)
        let reached = app.staticTexts["importClients.choose.title"].waitToExist(timeout: 15)
        keep(app, "04 After Done", private: true)
        XCTAssertTrue(reached, "Done in the picker must lead to the choice step, not close the import")
        note("rows offered: \(choiceRowCount(app)), rows that cannot be imported: \(skippedRowCount(app))")
        // Her list must be readable for Import to work: a notice here says why it would not (never a contact's data).
        let problem = app.descendants(matching: .any)["importClients.problem"]
        XCTAssertFalse(problem.exists, "the choice step shows a problem before Import: \(problem.label)")

        // Leave without importing.
        app.tapButton("importClients.backButton")
        app.tapButton("importClients.cancelButton")
        XCTAssertTrue(app.tabBars.firstMatch.waitToExist(timeout: 5), "the import closed")
        keep(app, "05 Back on Clients")
        #endif
    }

    // MARK: - Helpers

    /// Sample contacts of the simulator (by last name) whose numbers a US workspace takes as a client's phone: Kate
    /// Bell's (415) and Daniel Higgins's (408). Not the first two of the list: John Appleseed's numbers are both
    /// toll-free (888), which no country takes as a client's phone (`notAContactType`), so he is rightly skipped.
    private static let contactsWithClientNumbers = ["Bell", "Higgins"]

    /// Taps Phone contacts and waits for the system picker's list. Skips when the phone has no contacts to choose.
    private func openPicker(_ app: XCUIApplication) throws {
        app.tapButton("importClients.source.contacts")
        let list = app.otherElements["ContactsListView"]
        XCTAssertTrue(list.waitToExist(timeout: 15), "the system contact picker did not open")
        keep(app, "03 Picker", private: true)
        if !contactCells(app).firstMatch.exists { throw XCTSkip("No contacts on this phone to choose from.") }
    }

    /// The picker's contact rows: the ones with a selection circle (its section headers have none). The identifier
    /// of the circle image is the symbol name, the same in every language.
    private func contactCells(_ app: XCUIApplication) -> XCUIElementQuery {
        app.otherElements["ContactsListView"].cells.containing(.image, identifier: "circle")
    }

    /// Ticks the first `count` contacts. A ticked row loses its empty circle, so the first match is always the next.
    private func tickContacts(_ app: XCUIApplication, count: Int) throws {
        guard contactCells(app).count >= count else { throw XCTSkip("Fewer than \(count) contacts on this phone.") }
        for _ in 0..<count { contactCells(app).element(boundBy: 0).tap() }
        note("contacts ticked: \(count)")
    }

    /// Ticks the simulator's sample contacts whose name holds each of `names`. Skips when one is not there (a
    /// simulator whose contacts were changed).
    private func tickContacts(_ app: XCUIApplication, named names: [String]) throws {
        for name in names {
            let cell = contactCells(app).containing(NSPredicate(format: "label CONTAINS %@", name)).firstMatch
            guard cell.exists else { throw XCTSkip("The sample contact \(name) is not on this simulator.") }
            cell.tap()
        }
        note("contacts ticked: \(names.count)")
    }

    /// The picker's own navigation bar: the one whose leading button is the system `BackButton` (its Cancel). Its
    /// title changes with the list shown and the language, so it is found by that button. Done is its last button.
    private func pickerBar(_ app: XCUIApplication) -> XCUIElement {
        app.navigationBars.containing(.button, identifier: "BackButton").firstMatch
    }

    private func tapDone(_ app: XCUIApplication) {
        let done = pickerBar(app).buttons.allElementsBoundByIndex.last
        XCTAssertNotNil(done, "no Done in the picker")
        done?.tap()
    }

    private func cancelPicker(_ app: XCUIApplication) {
        let cancel = pickerBar(app).buttons["BackButton"]
        XCTAssertTrue(cancel.exists, "no Cancel in the picker")
        cancel.tap()
        _ = app.otherElements["ContactsListView"].waitToVanish(timeout: 5)
    }

    private func choiceRowCount(_ app: XCUIApplication) -> Int {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'importClients.row.'")).count
    }

    private func skippedRowCount(_ app: XCUIApplication) -> Int {
        app.descendants(matching: .any)
            .matching(NSPredicate(
                format: "identifier BEGINSWITH 'importClients.skipped.' AND identifier != 'importClients.skipped.title'"
            )).count
    }

    /// Launches the installed app as she uses it and waits for Home, through the Face ID lock if it shows.
    private func launchSignedIn() throws -> XCUIApplication {
        let app = XCUIApplication()
        app.launch()
        if app.staticTexts["home.greeting"].waitToExist(timeout: 8) { return app }
        if app.staticTexts["locked.title"].exists {
            if app.buttons["locked.unlockButton"].exists { app.buttons["locked.unlockButton"].tap() }
            if app.staticTexts["home.greeting"].waitToExist(timeout: 45) { return app }
            // 2026-12-07: a key that opens none of her records keeps Locked with its own card (the cause of "Could not
            // save the import" on the owner's iPhone 15 Pro). Said by itself, so a run tells it from a missed Face ID.
            if app.descendants(matching: .any)["locked.error.keyMismatch"].exists {
                keep(app, "00 Key does not open her records")
                note("locked: the key on this iPhone opens none of her records (keyMismatch)")
                throw XCTSkip("This iPhone's key does not open her records: unlock with her 12-word backup key first.")
            }
            throw XCTSkip("Still locked: look at the iPhone for Face ID, or turn the lock off in More > Privacy.")
        }
        keep(app, "00 Not on Home")
        throw XCTSkip("Not signed in to a set-up workspace on this iPhone.")
    }

    /// A screenshot in the result bundle. `private` ones may show her contacts, so they are kept only on a failure.
    private func keep(_ app: XCUIApplication, _ name: String, private isPrivate: Bool = false) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = isPrivate ? .deleteOnSuccess : .keepAlways
        add(shot)
    }

    private func note(_ text: String) {
        let item = XCTAttachment(string: text)
        item.name = "note"
        item.lifetime = .keepAlways
        add(item)
    }
}
