//
//  TreatmentFlowUITests+SignHere.swift
//  BelloHubUITests
//

import XCTest

extension TreatmentFlowUITests {
    /// P4 (D243): her consent Ana has not signed shows in the visit as "Sign here"; it opens client mode on it, and
    /// handing back mid-way keeps nothing and leaves it unsigned.
    func testSignHereOpensClientModeOnHerUnsignedConsent() {
        let app = XCUIApplication.launchedOnTreatmentFlow(extraArguments: ["-uiClientMode", "-uiPlan", "active"])
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        let row = app.buttons["visitForm.signHere.C0FFEE00-0000-4000-8000-0000000D0001"]
        XCTAssertTrue(row.waitToExist(timeout: 15) || app.scrollUntilExists(row), "no Sign here for her consent")
        app.scrollAboveBottomBar(row)
        row.tap()
        XCTAssertTrue(app.element("clientMode.header").waitToExist(timeout: 15), "client mode did not open")
        app.tapButton("clientMode.handBack")
        app.tapButton("clientMode.handBack.confirm")
        XCTAssertTrue(app.element("clientMode").waitToVanish(timeout: 15), "Hand back did not close client mode")
        XCTAssertTrue(row.waitToExist(timeout: 5), "an unsigned consent left the visit")
    }
}
