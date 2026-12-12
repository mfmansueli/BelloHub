//
//  DeviceAccessUITests.swift
//  BelloHubUITests
//

import XCTest

/// A new iPhone without her key (K4, K5, K20, K21): it asks, her other device (`UITestDeviceApprovalRepository`, real
/// cryptography) joins and approves; the number is the one both sides compute from the fixed test values.
final class DeviceAccessUITests: XCTestCase {
    /// The number for the fixed values of `-uiDevices newDevice`: this iPhone's key 0x05, its value 0x02, the other
    /// device's 0x03 (computed outside the app with the D348 formula).
    private let expectedNumber = "1 1 7 0 9 4"

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testTheNumberMatchesAndTheKeyOpensTheApp() {
        let app = launched("newDevice")
        let number = app.staticTexts["approval.number"]
        XCTAssertTrue(number.waitToExist(timeout: 20), "no number on K4")
        XCTAssertEqual(number.label, expectedNumber)
        keep(app, "K4 number")
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 30), "the key did not open the app")
    }

    @MainActor
    func testARefusedRequestSignsOutAndSaysSoOnce() {
        let app = launched("newDeviceRefused")
        XCTAssertTrue(app.staticTexts["removedHere.title"].waitToExist(timeout: 30), "no notice after It's not me")
        keep(app, "K21 refused")
        app.buttons["removedHere.signInButton"].tap()
        XCTAssertTrue(app.staticTexts["removedHere.title"].waitToVanish(timeout: 5))
    }

    @MainActor
    func testAnExpiredRequestOffersANewNumber() {
        let app = launched("newDeviceExpired")
        XCTAssertTrue(app.buttons["deviceAccess.newNumberButton"].waitToExist(timeout: 30), "no K20")
        XCTAssertTrue(app.buttons["deviceAccess.recoveryKeyButton"].exists)
        keep(app, "K20 expired")
        app.buttons["deviceAccess.noOtherDeviceButton"].tap()
        XCTAssertTrue(app.staticTexts["noKey.title"].waitToExist(timeout: 5), "no K22")
        keep(app, "K22 no other device")
    }

    // MARK: - Helpers

    @MainActor
    private func launched(_ scenario: String) -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiDevices", scenario])
        XCTAssertTrue(app.staticTexts["deviceAccess.title"].waitToExist(timeout: 20), "no K4 without a key")
        return app
    }

    @MainActor
    private func keep(_ app: XCUIApplication, _ name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
}
