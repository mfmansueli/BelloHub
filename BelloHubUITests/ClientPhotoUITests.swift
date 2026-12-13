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

        // One notice at a time beside the allergies (decision 10, `CoverNoticeOrder`): her health form, which this
        // inbox serves too, comes before the photo, so the photo waits until she has opened the form. Whether the form
        // had arrived when the record opened was a race (the Full run of 2026-12-13 lost it).
        let news = app.element("clientRecord.news")
        XCTAssertTrue(news.waitToExist(timeout: 30), "her health form is not new on her record")
        news.tap()
        XCTAssertTrue(app.element("healthAnswer.header").waitToExist(timeout: 10), "her health form did not open")
        app.navigationBars.buttons.firstMatch.tap()

        let offer = app.element("clientRecord.photoOffer")
        XCTAssertTrue(offer.waitToExist(timeout: 30), "the second photo is not offered on her record")
        XCTAssertTrue(app.buttons["clientRecord.photoOffer.use"].exists, "the offer has no Use")
        let notNow = app.buttons["clientRecord.photoOffer.notNow"]
        XCTAssertTrue(notNow.exists, "the offer has no Not now")

        app.bringIntoView(notNow)
        notNow.tap()

        XCTAssertTrue(offer.waitToVanish(timeout: 5), "the offer stayed after Not now")
    }

    /// D206: the photo that waits on her record waits in Alerts too, and Not now there lets it go from both.
    func testTheSecondPhotoWaitsInAlertsToo() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiInbox", "clientPhoto"])
        app.openAlertsTab()
        let row = app.element("alerts.photo.\(Self.secondItemID)")
        XCTAssertTrue(row.waitToExist(timeout: 30), "the second photo is not in Alerts")
        XCTAssertTrue(app.buttons["alerts.photo.\(Self.secondItemID).use"].exists, "the row has no Use")
        let notNow = app.buttons["alerts.photo.\(Self.secondItemID).notNow"]
        XCTAssertTrue(notNow.exists, "the row has no Not now")

        app.bringIntoView(notNow)
        notNow.tap()

        XCTAssertTrue(row.waitToVanish(timeout: 5), "the row stayed after Not now")
        app.openClientsTab()
        let helena = app.clientRows.matching(NSPredicate(format: "label CONTAINS %@", "Helena")).firstMatch
        XCTAssertTrue(helena.waitToExist(timeout: 10))
        helena.tap()
        XCTAssertFalse(
            app.element("clientRecord.photoOffer").waitToExist(timeout: 2), "her record still offers the photo"
        )
    }

    /// `UITestClientPhotoFixtures.secondItemID`, which the app target owns.
    private static let secondItemID = "7f0f4c6e-1c2b-4d6a-9a1e-000000000012"

    func testAClientWithNoPhotoCanHaveOneTakenAtHerVisit() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.upcoming")

        let take = app.buttons["appointment.photo.take"]
        XCTAssertTrue(take.waitToExist(timeout: 10), "the appointment does not offer to take her photo")
        XCTAssertTrue(app.element("appointment.photo").exists)
    }
}
