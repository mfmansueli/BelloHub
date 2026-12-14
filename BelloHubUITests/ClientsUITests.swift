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
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "Home did not open")
        let card = app.element("home.registrationCard")
        XCTAssertTrue(card.waitToExist(timeout: 8), "no registration card with 2 left")
        XCTAssertTrue(app.element("home.registrationCard.title").label.contains("2 free registrations left"))
        app.bringIntoView(app.buttons["home.registrationCard.plansButton"])
        app.tapButton("home.registrationCard.plansButton")
        XCTAssertTrue(app.element("plan.status").waitToExist(timeout: 5), "Plan did not open")
        app.tapButton("paywall.closeButton")
        app.bringIntoView(app.buttons["home.registrationCard.dismissButton"])
        app.tapButton("home.registrationCard.dismissButton")
        XCTAssertTrue(app.waitUntilGone(card), "Not now left the card")

        app.openClientsTab()
        let counter = app.element("clients.registrationLine.counter")
        XCTAssertTrue(counter.waitToExist(timeout: 5), "no counter on the Clients list")
        XCTAssertTrue(counter.label.contains("8 of 10 free registrations used"), counter.label)
        app.tapButton("clients.registrationLine.plansButton")
        XCTAssertTrue(app.element("plan.status").waitToExist(timeout: 5), "Plan did not open from Clients")
        app.tapButton("paywall.closeButton")
    }

    func testAnAllergyWrittenInClientKnowledgeShowsOnHerProfile() {
        let app = XCUIApplication.launchedOnHome()
        app.openClientsTab()
        XCTAssertTrue(app.clientRows.firstMatch.waitToExist(timeout: 5), "no clients")
        app.clientRows.firstMatch.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 5))
        app.showRecordSection(2)
        app.openKnowledgeLists()
        // One way to add (the prototype's editor): the dashed "+ New option" chip asks for the word.
        app.tapButton("clientKnowledge.newOption.allergies")
        app.type("Latex", intoField: "optionAdd.field")
        app.tapButton("optionAdd.confirm")
        let chip = app.buttons["clientKnowledge.chip.allergies.Latex"]
        XCTAssertTrue(chip.waitToExist(timeout: 5), "the allergy is not a chosen chip")
        XCTAssertTrue(chip.isSelected, "the new allergy is not chosen")
        // A new word is this client's only (D297): untick it and it leaves the list, as it is not a suggestion.
        chip.tap()
        XCTAssertTrue(chip.waitToVanish(timeout: 5), "an unticked word of this client only stayed on the list")
        app.tapButton("clientKnowledge.newOption.allergies")
        app.type("Latex", intoField: "optionAdd.field")
        app.tapButton("optionAdd.confirm")
        XCTAssertTrue(chip.waitToExist(timeout: 5), "the allergy is not a chosen chip again")
        app.tapButton("clientKnowledge.saveButton")
        app.showRecordSection(0)
        let important = app.element("clientProfile.summary.important")
        XCTAssertTrue(important.waitToExist(timeout: 5), "no allergy warning on the profile")
        XCTAssertTrue(important.label.contains("Latex"))
    }

    /// CLI-03: merging two profiles with different phones asks which one to keep, and nothing else.
    func testMergingProfilesWithTwoPhonesAsksWhichToKeep() {
        let app = XCUIApplication.launchedOnHome()
        app.openClientsTab()
        let ana = app.clientRows.matching(NSPredicate(format: "label CONTAINS %@", "Ana Costa")).firstMatch
        XCTAssertTrue(ana.waitToExist(timeout: 5), "no Ana Costa")
        ana.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 5))
        app.openClientEdit()
        XCTAssertTrue(app.textFields["clientEdit.nameField"].waitToExist(timeout: 5))
        app.swipeUp()
        app.tapButton("clientEdit.mergeRow")
        XCTAssertTrue(app.element("clientMerge.list").waitToExist(timeout: 5))
        let beatriz = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH %@ AND label CONTAINS %@", "clientMerge.row.", "Beatriz"
        )).firstMatch
        XCTAssertTrue(beatriz.waitToExist(timeout: 5), "no Beatriz to merge with")
        beatriz.tap()

        XCTAssertTrue(app.element("clientMerge.conflicts").waitToExist(timeout: 5),
                      "the two phones were not asked")
        let otherPhone = app.buttons["clientMerge.conflict.phone.merged"]
        XCTAssertTrue(otherPhone.waitToExist(timeout: 5), "Beatriz's phone is not offered")
        // CL-17: the number as people write it, never the stored digits in one run.
        XCTAssertNil(otherPhone.label.range(of: "[0-9]{6,}", options: .regularExpression), otherPhone.label)
        otherPhone.tap()
        app.tapButton("clientMerge.conflicts.mergeButton")

        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 10), "the merge did not finish")
        XCTAssertFalse(app.element("clientMerge.conflicts").exists)
    }

    /// Stopping online booking for a client with no phone says the booking page cannot stop her: it knows clients by
    /// phone (CLIENTS-HEALTH-02).
    func testStoppingOnlineBookingWithoutAPhoneSaysItIsOnlyInTheApp() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        app.openClientsTab()
        app.tapButton("clients.addButton")
        app.type("Ana Costa", intoField: "newClient.nameField")
        app.type("11981234410", intoField: "newClient.phoneField")
        app.type("11981234410", intoField: "newClient.confirmPhoneField")
        app.type("ana@example.com", intoField: "newClient.emailField")
        app.type("ana@example.com", intoField: "newClient.confirmEmailField")
        app.tapButton("newClient.saveButton")
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 5))

        // Stop first (the phone keyboard has no key to put it away), then clear her phone.
        app.openClientEdit()
        let stop = app.switches["clientEdit.stopBookingToggle"]
        XCTAssertTrue(stop.waitToExist(timeout: 5))
        for _ in 0 ..< 8 where !stop.isHittable { app.swipeUp() }
        app.flipSwitch("clientEdit.stopBookingToggle", opens: app.element("clientEdit.stopReasonField"))
        XCTAssertTrue(app.element("clientEdit.stopReasonField").waitToExist(timeout: 5), "the switch is off")
        let phone = app.textFields["clientEdit.phoneField"]
        for _ in 0 ..< 6 where !phone.isHittable { app.swipeDown() }
        app.replaceText(inField: "clientEdit.phoneField", with: "")

        XCTAssertTrue(app.element("clientEdit.onlineBookingStatus").waitToExist(timeout: 5), "no note")
    }

    /// D62-2 (CLI-02): the e-mail is optional; a client with a confirmed phone and no e-mail saves.
    func testANewClientWithoutAnEmailSaves() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        app.openClientsTab()
        app.tapButton("clients.addButton")
        app.type("Bia Souza", intoField: "newClient.nameField")
        app.type("11981234410", intoField: "newClient.phoneField")
        app.type("11981234410", intoField: "newClient.confirmPhoneField")
        app.tapButton("newClient.saveButton")

        let name = app.staticTexts["clientProfile.name"]
        XCTAssertTrue(name.waitToExist(timeout: 5), "a client without an e-mail did not save")
        XCTAssertEqual(name.label, "Bia Souza")
    }

    /// CLI-18, CLI-20, CLI-24: "Save and book" saves the client and opens New appointment for her; her record, with
    /// nothing booked, leads with Book next visit; her row in the list books with a swipe.
    func testSaveAndBookOpensNewAppointmentForTheNewClient() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        app.openClientsTab()
        app.tapButton("clients.addButton")
        app.type("Bia Souza", intoField: "newClient.nameField")
        app.type("11981234410", intoField: "newClient.phoneField")
        app.type("11981234410", intoField: "newClient.confirmPhoneField")
        app.tapButton("newClient.saveAndBookButton")

        XCTAssertTrue(app.buttons["newAppointment.confirmButton"].waitToExist(timeout: 10), "no New appointment")
        app.tapButton("newAppointment.cancelButton")
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 10), "her profile is behind it")
        XCTAssertTrue(app.buttons["clientRecord.next.bookButton"].exists, "nothing booked: Book leads")
        XCTAssertTrue(app.buttons["clientRecord.registerButton"].exists, "Register visit stays at hand")

        app.goBack()
        let row = app.clientRows.firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 5))
        row.swipeLeft()
        let book = app.buttons
            .matching(NSPredicate(format: "identifier BEGINSWITH %@", "clients.row.book.")).firstMatch
        XCTAssertTrue(book.waitToExist(timeout: 5), "no Book on the row")
        book.tap()
        XCTAssertTrue(app.buttons["newAppointment.confirmButton"].waitToExist(timeout: 10))
    }

    /// CLI-19: a first-time walk-in is added inside Register visit's client picker; saving her opens her visit form.
    func testNewClientFromTheRegisterVisitPickerOpensHerVisitForm() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        app.tapButton("home.quick.registerVisit")
        app.tapButton("clientPicker.newClientButton")
        app.type("Carla Dias", intoField: "newClient.nameField")
        app.type("11981234411", intoField: "newClient.phoneField")
        app.type("11981234411", intoField: "newClient.confirmPhoneField")
        app.tapButton("newClient.saveButton")
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 10), "no visit form for her")
    }

    /// A30 (D237): right after she saves a new client, her record suggests "Send health form"; Send opens the message
    /// with the form and puts the suggestion away, and it is not offered again when she opens the record later.
    func testSavingANewClientOffersTheHealthFormOnce() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        app.openClientsTab()
        app.tapButton("clients.addButton")
        app.type("Bia Souza", intoField: "newClient.nameField")
        app.type("11981234410", intoField: "newClient.phoneField")
        app.type("11981234410", intoField: "newClient.confirmPhoneField")
        app.tapButton("newClient.saveButton")

        let send = app.buttons["clientProfile.healthFormNext.send"]
        XCTAssertTrue(send.waitToExist(timeout: 5), "no Send health form after saving a new client")
        XCTAssertTrue(app.buttons["clientProfile.healthFormNext.later"].exists, "no Later")
        app.bringIntoView(send)
        send.tap()
        XCTAssertTrue(app.buttons["formSend.closeButton"].waitToExist(timeout: 10), "Send did not open the Send sheet")
        app.tapButton("formSend.closeButton")
        XCTAssertTrue(app.waitUntilGone(send), "the suggestion stayed after Send")

        // Opened again from the list, her record does not offer it: only right after the save.
        app.goBack()
        let row = app.clientRows.firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 5))
        row.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 5))
        XCTAssertFalse(send.exists, "the suggestion came back on a later visit to her record")
    }

    func testAddAClientFindHerOpenHerProfileAndEditHerName() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))

        // An empty workspace invites her to add the first client.
        app.openClientsTab()
        XCTAssertTrue(app.element("clients.empty").waitToExist(timeout: 5))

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
        XCTAssertTrue(name.waitToExist(timeout: 5))
        XCTAssertEqual(name.label, "Ana Costa")

        // She is in the list.
        app.goBack()
        let row = app.clientRows.firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 5))
        XCTAssertTrue(row.label.contains("Ana Costa"), "row says: \(row.label)")

        // Open her profile from the list and edit her name.
        row.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 5))
        app.openClientEdit()
        app.replaceText(inField: "clientEdit.nameField", with: "Ana Maria Costa")
        app.tapButton("clientEdit.saveButton")

        // The profile shows the new name at once, and so does the list.
        let renamed = app.staticTexts["clientProfile.name"]
        XCTAssertTrue(renamed.waitToExist(timeout: 5))
        XCTAssertEqual(renamed.label, "Ana Maria Costa")
        app.goBack()
        XCTAssertTrue(app.clientRows.firstMatch.waitToExist(timeout: 5))
        XCTAssertTrue(app.clientRows.firstMatch.label.contains("Ana Maria Costa"))
    }

    /// D208: a client on the list twice (the same phone, filed on two devices) gets one quiet line: Merge opens
    /// "Merge with a duplicate" with the copy first; Keep both lets the line go.
    func testADoubledClientLineOpensTheMergeAndKeepBothLetsItGo() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "doubledClient"])
        app.openClientsTab()
        let line = app.buttons["clients.doubled"]
        XCTAssertTrue(line.waitToExist(timeout: 10), "no line for the doubled client")
        XCTAssertTrue(line.label.contains("Camila Rocha"), line.label)

        line.tap()
        app.tapButton("clients.doubled.mergeButton")
        XCTAssertTrue(app.element("clientMerge.list").waitToExist(timeout: 5), "Merge did not open the merge sheet")
        let first = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "clientMerge.row.")).firstMatch
        XCTAssertTrue(first.waitToExist(timeout: 5))
        XCTAssertTrue(first.label.contains("Camila"), "the copy is not offered first: \(first.label)")
        app.tapButton("clientMerge.cancelButton")

        XCTAssertTrue(line.waitToExist(timeout: 5))
        line.tap()
        app.tapButton("clients.doubled.keepButton")
        XCTAssertTrue(line.waitToVanish(timeout: 5), "Keep both did not let the line go")
    }
}

// MARK: - New client allergies

extension ClientsUITests {
    /// AL-02, CV-CL2: Allergies on New client is one row under Tags; it pushes the list, a new word typed there comes
    /// back ticked, the row shows it, and the saved client's record warns about it.
    func testAnAllergyChosenWhileAddingAClientShowsOnHerRecord() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        app.openClientsTab()
        app.tapButton("clients.addButton")
        app.type("Bia Souza", intoField: "newClient.nameField")
        app.type("11981234410", intoField: "newClient.phoneField")
        app.type("11981234410", intoField: "newClient.confirmPhoneField")

        let row = app.buttons["newClient.allergiesRow"]
        XCTAssertTrue(row.waitToExist(timeout: 5), "no Allergies row")
        app.bringIntoView(row)
        row.tap()
        app.tapButton("newClient.allergies.addOption")
        app.type("Latex", intoField: "optionAdd.field")
        app.tapButton("optionAdd.confirm")
        let option = app.buttons["newClient.allergy.Latex"]
        XCTAssertTrue(option.waitToExist(timeout: 5), "the new allergy is not on the list")
        XCTAssertTrue(option.isSelected, "the new allergy is not ticked")
        app.goBack()
        XCTAssertTrue(row.waitToExist(timeout: 5), "Back did not return to the form")
        XCTAssertTrue(row.label.contains("Latex"), "the row does not show the allergy: \(row.label)")

        app.tapButton("newClient.saveButton")
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 5), "the client did not save")
        let important = app.element("clientProfile.summary.important")
        XCTAssertTrue(important.waitToExist(timeout: 5), "no allergy warning on the record")
        XCTAssertTrue(important.label.contains("Latex"))
    }
}
