//
//  TreatmentFlowUITests+CareMoments.swift
//  BelloHubUITests
//

import XCTest

extension TreatmentFlowUITests {
    private var consentID: String { "C0FFEE00-0000-4000-8000-0000000D0001" }

    /// P8 (F13, D247): the consent her service suggests comes first in "Before you start", with Sign here and Send; it
    /// never stops the visit.
    func testBeforeYouStartPutsTheServiceConsentFirst() {
        let app = XCUIApplication.launchedOnTreatmentFlow(
            extraArguments: ["-uiClientMode", "-uiCareMoments", "-uiPlan", "active"]
        )
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        let row = app.element("visitForm.care.consent.\(consentID)")
        XCTAssertTrue(row.waitToExist(timeout: 15) || app.scrollUntilExists(row), "no row for the service's consent")
        XCTAssertTrue(row.label.contains("Microneedling consent"), row.label)
        XCTAssertTrue(app.buttons["visitForm.signHere.\(consentID)"].exists, "no Sign here on the suggested consent")
        XCTAssertTrue(app.buttons["visitForm.care.send.\(consentID)"].exists, "no Send on the suggested consent")
        XCTAssertTrue(app.buttons["treatmentFlow.form.saveButton"].isEnabled, "the suggestion blocks the visit")
    }

    /// P9 (F15a, D252): her health form is 8 months old, so Before you start offers Update here, which hands the iPhone
    /// to the client on the health form.
    func testUpdateHereOpensTheHealthFormInClientMode() {
        let app = XCUIApplication.launchedOnTreatmentFlow(extraArguments: ["-uiClientMode", "-uiCareMoments"])
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        let update = app.buttons["visitForm.care.health.updateHere"]
        XCTAssertTrue(update.waitToExist(timeout: 15) || app.scrollUntilExists(update), "no Update here")
        app.scrollUntilHittable(update)
        update.tap()
        XCTAssertTrue(app.element("clientMode.header").waitToExist(timeout: 15), "client mode did not open")
    }

    /// P8 (F14, D248): with a form that asks for photos, What now plans the follow-up photos on the day she picks.
    func testWhatNowPlansTheFollowUpPhotos() {
        let app = XCUIApplication.launchedOnTreatmentFlow(extraArguments: ["-uiClientMode", "-uiCareMoments"])
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        app.takeScriptedVisitPhoto()
        app.tapButton("treatmentFlow.form.saveButton")
        XCTAssertTrue(app.element("treatmentFlow.saved").waitToExist(timeout: 15))
        let step = app.buttons["treatmentFlow.saved.followUpPhotos"]
        XCTAssertTrue(step.waitToExist(timeout: 10) || app.scrollUntilExists(step), "no follow-up photos step")
        app.scrollAboveBottomBar(step)
        let before = step.label
        step.tap()
        // A confirmation dialog's button shows twice in the tree (the sheet's and its own), with one identifier.
        let week = app.buttons["treatmentFlow.saved.followUpPhotos.7"].firstMatch
        XCTAssertTrue(week.waitToExist(timeout: 10), "no day to choose")
        week.tap()
        let planned = XCUIElement.poll(timeout: 10) { step.exists && step.label != before }
        XCTAssertTrue(planned, "the step does not say it is planned: \(step.label)")
    }
}
