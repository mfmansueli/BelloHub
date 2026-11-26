//
//  ClientsUITests.swift
//  BelloHubUITests
//

import XCTest

/// The Clients flow: add a client from the Clients tab, find her in the list, open her profile and rename her.
@MainActor
final class ClientsUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// FT-12: with 8 of the 10 free registrations used, Home's card says 2 are left and opens Plan, and "Not now" puts
    /// it away; the Clients list starts with the counter, which opens Plan too.
    func testTheFreeRegistrationCounterOnHomeAndClientsOpensPlan() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiPlan", "none", "-uiRegisteredClients", "8"]
        )
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 10), "Home did not open")
        let card = app.element("home.registrationCard")
        XCTAssertTrue(card.waitForExistence(timeout: 8), "no registration card with 2 left")
        XCTAssertTrue(app.element("home.registrationCard.title").label.contains("2 free registrations left"))
        app.bringIntoView(app.buttons["home.registrationCard.plansButton"])
        app.tapButton("home.registrationCard.plansButton")
        XCTAssertTrue(app.element("plan.status").waitForExistence(timeout: 5), "Plan did not open")
        app.tapButton("paywall.closeButton")
        app.bringIntoView(app.buttons["home.registrationCard.dismissButton"])
        app.tapButton("home.registrationCard.dismissButton")
        XCTAssertTrue(app.waitUntilGone(card), "Not now left the card")

        app.openClientsTab()
        let counter = app.element("clients.registrationLine.counter")
        XCTAssertTrue(counter.waitForExistence(timeout: 5), "no counter on the Clients list")
        XCTAssertTrue(counter.label.contains("8 of 10 free registrations used"), counter.label)
        app.tapButton("clients.registrationLine.plansButton")
        XCTAssertTrue(app.element("plan.status").waitForExistence(timeout: 5), "Plan did not open from Clients")
        app.tapButton("paywall.closeButton")
    }

    func testAnAllergyWrittenInClientKnowledgeShowsOnHerProfile() {
        let app = XCUIApplication.launchedOnHome()
        app.openClientsTab()
        XCTAssertTrue(app.clientRows.firstMatch.waitForExistence(timeout: 5), "no clients")
        app.clientRows.firstMatch.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitForExistence(timeout: 5))
        app.showRecordSection(2)
        app.tapRow("clientProfile.knowledgeEditButton", expecting: "clientKnowledge.lists")
        app.type("Latex", intoField: "clientKnowledge.addField.allergies")
        app.tapButton("clientKnowledge.addButton.allergies")
        app.tapButton("clientKnowledge.doneButton")
        app.showRecordSection(0)
        let important = app.element("clientProfile.important")
        XCTAssertTrue(important.waitForExistence(timeout: 5), "no allergy warning on the profile")
        XCTAssertTrue(important.label.contains("Latex"))
    }

    /// CLI-03: merging two profiles with different phones asks which one to keep, and nothing else.
    func testMergingProfilesWithTwoPhonesAsksWhichToKeep() {
        let app = XCUIApplication.launchedOnHome()
        app.openClientsTab()
        let ana = app.clientRows.matching(NSPredicate(format: "label CONTAINS %@", "Ana Costa")).firstMatch
        XCTAssertTrue(ana.waitForExistence(timeout: 5), "no Ana Costa")
        ana.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitForExistence(timeout: 5))
        app.tapButton("clientProfile.editAction")
        XCTAssertTrue(app.textFields["clientEdit.nameField"].waitForExistence(timeout: 5))
        app.swipeUp()
        app.tapButton("clientEdit.mergeRow")
        XCTAssertTrue(app.element("clientMerge.list").waitForExistence(timeout: 5))
        let beatriz = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH %@ AND label CONTAINS %@", "clientMerge.row.", "Beatriz"
        )).firstMatch
        XCTAssertTrue(beatriz.waitForExistence(timeout: 5), "no Beatriz to merge with")
        beatriz.tap()

        XCTAssertTrue(app.element("clientMerge.conflicts").waitForExistence(timeout: 5),
                      "the two phones were not asked")
        let otherPhone = app.buttons["clientMerge.conflict.phone.merged"]
        XCTAssertTrue(otherPhone.waitForExistence(timeout: 5), "Beatriz's phone is not offered")
        otherPhone.tap()
        app.tapButton("clientMerge.conflicts.mergeButton")

        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitForExistence(timeout: 10), "the merge did not finish")
        XCTAssertFalse(app.element("clientMerge.conflicts").exists)
    }

    /// Stopping online booking for a client with no phone says the booking page cannot stop her: it knows clients by
    /// phone (CLIENTS-HEALTH-02).
    func testStoppingOnlineBookingWithoutAPhoneSaysItIsOnlyInTheApp() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 5))
        app.openClientsTab()
        app.tapButton("clients.addButton")
        app.type("Ana Costa", intoField: "newClient.nameField")
        app.type("11981234410", intoField: "newClient.phoneField")
        app.type("11981234410", intoField: "newClient.confirmPhoneField")
        app.type("ana@example.com", intoField: "newClient.emailField")
        app.type("ana@example.com", intoField: "newClient.confirmEmailField")
        app.tapButton("newClient.saveButton")
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitForExistence(timeout: 5))

        // Stop first (the phone keyboard has no key to put it away), then clear her phone.
        app.tapButton("clientProfile.editAction")
        let stop = app.switches["clientEdit.stopBookingToggle"]
        XCTAssertTrue(stop.waitForExistence(timeout: 5))
        for _ in 0 ..< 8 where !stop.isHittable { app.swipeUp() }
        stop.tap()
        XCTAssertTrue(app.element("clientEdit.stopReasonField").waitForExistence(timeout: 5), "the switch is off")
        let phone = app.textFields["clientEdit.phoneField"]
        for _ in 0 ..< 6 where !phone.isHittable { app.swipeDown() }
        app.replaceText(inField: "clientEdit.phoneField", with: "")

        XCTAssertTrue(app.element("clientEdit.onlineBookingStatus").waitForExistence(timeout: 5), "no note")
    }

    /// D62-2 (CLI-02): the e-mail is optional; a client with a confirmed phone and no e-mail saves.
    func testANewClientWithoutAnEmailSaves() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 5))
        app.openClientsTab()
        app.tapButton("clients.addButton")
        app.type("Bia Souza", intoField: "newClient.nameField")
        app.type("11981234410", intoField: "newClient.phoneField")
        app.type("11981234410", intoField: "newClient.confirmPhoneField")
        app.tapButton("newClient.saveButton")

        let name = app.staticTexts["clientProfile.name"]
        XCTAssertTrue(name.waitForExistence(timeout: 5), "a client without an e-mail did not save")
        XCTAssertEqual(name.label, "Bia Souza")
    }

    /// CLI-18, CLI-20, CLI-24: "Save and book" saves the client and opens New appointment for her; her record, with
    /// nothing booked, leads with Book next visit; her row in the list books with a swipe.
    func testSaveAndBookOpensNewAppointmentForTheNewClient() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 5))
        app.openClientsTab()
        app.tapButton("clients.addButton")
        app.type("Bia Souza", intoField: "newClient.nameField")
        app.type("11981234410", intoField: "newClient.phoneField")
        app.type("11981234410", intoField: "newClient.confirmPhoneField")
        app.tapButton("newClient.saveAndBookButton")

        XCTAssertTrue(app.buttons["newAppointment.confirmButton"].waitForExistence(timeout: 10), "no New appointment")
        app.tapButton("newAppointment.cancelButton")
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitForExistence(timeout: 10), "her profile is behind it")
        XCTAssertTrue(app.buttons["clientRecord.next.bookButton"].exists, "nothing booked: Book leads")
        XCTAssertTrue(app.buttons["clientRecord.registerButton"].exists, "Register visit stays at hand")

        app.goBack()
        let row = app.clientRows.firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.swipeLeft()
        let book = app.buttons
            .matching(NSPredicate(format: "identifier BEGINSWITH %@", "clients.row.book.")).firstMatch
        XCTAssertTrue(book.waitForExistence(timeout: 5), "no Book on the row")
        book.tap()
        XCTAssertTrue(app.buttons["newAppointment.confirmButton"].waitForExistence(timeout: 10))
    }

    /// CLI-19: a first-time walk-in is added inside Register visit's client picker; saving her opens her visit form.
    func testNewClientFromTheRegisterVisitPickerOpensHerVisitForm() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 5))
        app.tapButton("home.quick.registerVisit")
        app.tapButton("clientPicker.newClientButton")
        app.type("Carla Dias", intoField: "newClient.nameField")
        app.type("11981234411", intoField: "newClient.phoneField")
        app.type("11981234411", intoField: "newClient.confirmPhoneField")
        app.tapButton("newClient.saveButton")
        XCTAssertTrue(app.element("treatmentFlow.form").waitForExistence(timeout: 10), "no visit form for her")
    }

    func testAddAClientFindHerOpenHerProfileAndEditHerName() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 5))

        // An empty workspace invites her to add the first client.
        app.openClientsTab()
        XCTAssertTrue(app.element("clients.empty").waitForExistence(timeout: 5))

        // New clients require contact details with double-entry confirmation.
        app.tapButton("clients.addButton")
        app.type("Ana Costa", intoField: "newClient.nameField")
        app.type("11981234410", intoField: "newClient.phoneField")
        app.type("11981234410", intoField: "newClient.confirmPhoneField")
        app.type("ana@example.com", intoField: "newClient.emailField")
        app.type("ana@example.com", intoField: "newClient.confirmEmailField")
        app.tapButton("newClient.saveButton")

        // Saving opens her profile.
        let name = app.staticTexts["clientProfile.name"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        XCTAssertEqual(name.label, "Ana Costa")

        // She is in the list.
        app.goBack()
        let row = app.clientRows.firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        XCTAssertTrue(row.label.contains("Ana Costa"), "row says: \(row.label)")

        // Open her profile from the list and edit her name.
        row.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitForExistence(timeout: 5))
        app.tapButton("clientProfile.editAction")
        app.replaceText(inField: "clientEdit.nameField", with: "Ana Maria Costa")
        app.tapButton("clientEdit.saveButton")

        // The profile shows the new name at once, and so does the list.
        let renamed = app.staticTexts["clientProfile.name"]
        XCTAssertTrue(renamed.waitForExistence(timeout: 5))
        XCTAssertEqual(renamed.label, "Ana Maria Costa")
        app.goBack()
        XCTAssertTrue(app.clientRows.firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.clientRows.firstMatch.label.contains("Ana Maria Costa"))
    }
}
