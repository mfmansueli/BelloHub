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
