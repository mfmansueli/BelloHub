//
//  ClientPhotoUITests.swift
//  BelloHubUITests
//

import XCTest

/// The client's photo from the booking page (D177), against the in-memory inbox server (`-uiInbox clientPhoto`):
/// Helena sends two photos after booking. The first becomes her photo; the second waits on her record as "Use the new
/// photo?", and Not now lets it go. A client with no photo has "No photo yet · Take photo" on her appointment.
@MainActor
final class ClientPhotoUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testASecondPhotoWaitsOnHerRecordUntilSheAnswers() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiInbox", "clientPhoto"])
        app.openClientsTab()
        let helena = app.clientRows.matching(NSPredicate(format: "label CONTAINS %@", "Helena")).firstMatch
        XCTAssertTrue(helena.waitToExist(timeout: 30), "Helena's booking did not reach the client list")
        helena.tap()

        let offer = app.element("clientRecord.photoOffer")
        XCTAssertTrue(offer.waitToExist(timeout: 30), "the second photo is not offered on her record")
        XCTAssertTrue(app.buttons["clientRecord.photoOffer.use"].exists, "the offer has no Use")
        let notNow = app.buttons["clientRecord.photoOffer.notNow"]
        XCTAssertTrue(notNow.exists, "the offer has no Not now")

        app.bringIntoView(notNow)
        notNow.tap()

        XCTAssertTrue(offer.waitToVanish(timeout: 5), "the offer stayed after Not now")
    }

    func testAClientWithNoPhotoCanHaveOneTakenAtHerVisit() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.upcoming")

        let take = app.buttons["appointment.photo.take"]
        XCTAssertTrue(take.waitToExist(timeout: 10), "the appointment does not offer to take her photo")
        XCTAssertTrue(app.element("appointment.photo").exists)
    }
}
