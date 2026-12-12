//
//  DeviceApprovalUITests.swift
//  BelloHubUITests
//

import XCTest

/// Her device answers a new one (K7-K10) and manages her devices (K15-K19). The new device is
/// `UITestDeviceApprovalRepository`, which opens what this iPhone seals, so an approval that would not open fails.
final class DeviceApprovalUITests: XCTestCase {
    /// The number for the fixed values of `-uiDevices approver`: the new device's key 0x07 and value 0x08, this
    /// iPhone's value 0x02 (computed outside the app with the D348 formula).
    private let expectedNumber = "8 0 0 8 0 4"

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testApprovingShowsTheSameNumberAndSealsTheKey() {
        let app = launchedWithRequest("approver")
        let number = app.staticTexts["approval.number"]
        XCTAssertTrue(number.waitToExist(timeout: 15), "no number after Show the number")
        XCTAssertEqual(number.label, expectedNumber)
        keep(app, "K7 number")
        app.buttons["deviceApproval.approveButton"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["deviceApproval.approved"].waitToExist(timeout: 10))
        keep(app, "K9 approved")
    }

    @MainActor
    func testItsNotMeRefuses() {
        let app = launchedWithRequest("approver")
        XCTAssertTrue(app.staticTexts["approval.number"].waitToExist(timeout: 15))
        app.buttons["deviceApproval.notMeButton"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["deviceApproval.refused"].waitToExist(timeout: 10))
        keep(app, "K10 refused")
    }

    @MainActor
    func testAKeyThatWasNotCommittedToIsRefusedForHer() {
        let app = launchedWithRequest("approverMismatch")
        XCTAssertTrue(app.descendants(matching: .any)["deviceApproval.checkFailed"].waitToExist(timeout: 15))
        XCTAssertFalse(app.buttons["deviceApproval.approveButton"].exists)
    }

    @MainActor
    func testRemovingAnotherDevice() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiDevices", "devices"])
        app.openSettingsRow("more.privacyRow")
        app.tapButton("privacy.devicesRow")
        let row = app.descendants(matching: .any)["devices.row.00000000-0000-4000-8000-0000000000b3"].firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 10), "no old device on the list")
        keep(app, "K16 devices")
        row.tap()
        XCTAssertTrue(app.buttons["deviceDetail.removeButton"].waitToExist(timeout: 5), "no K17")
        keep(app, "K17 device")
        app.buttons["deviceDetail.removeButton"].tap()
        XCTAssertTrue(app.buttons["deviceDetail.confirmRemoveButton"].waitToExist(timeout: 5), "no K18")
        keep(app, "K18 confirm")
        app.buttons["deviceDetail.confirmRemoveButton"].firstMatch.tap()
        XCTAssertTrue(row.waitToVanish(timeout: 10), "the removed device stayed on the list")
        keep(app, "K19 removed")
    }

    /// K16's swipe: Remove on the row, the question asked from that row, then the row leaves the list.
    @MainActor
    func testSwipingRemovesAnotherDevice() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiDevices", "devices"])
        app.openSettingsRow("more.privacyRow")
        app.tapButton("privacy.devicesRow")
        let row = app.descendants(matching: .any)["devices.row.00000000-0000-4000-8000-0000000000b3"].firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 10), "no old device on the list")
        row.swipeLeft()
        let remove = app.buttons["devices.removeAction"].firstMatch
        XCTAssertTrue(remove.waitToExist(timeout: 5), "no Remove on the swipe")
        remove.tap()
        let confirm = app.buttons["devices.confirmRemoveButton"].firstMatch
        XCTAssertTrue(confirm.waitToExist(timeout: 5), "no question after the swipe")
        confirm.tap()
        XCTAssertTrue(row.waitToVanish(timeout: 10), "the removed device stayed on the list")
    }

    @MainActor
    func testPrivacyShowsDevicesAndTheRecoveryKeyOffer() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiDevices", "devices"])
        app.openSettingsRow("more.privacyRow")
        XCTAssertTrue(app.buttons["privacy.devicesRow"].waitToExist(timeout: 10), "no K15")
        keep(app, "K15 privacy")
        app.tapButton("privacy.recoveryKeyRow")
        XCTAssertTrue(app.buttons["recoveryKey.saveButton"].waitToExist(timeout: 5), "no K11")
        keep(app, "K11 offer")
        app.buttons["recoveryKey.saveButton"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["recoveryKey.saved.title"].waitToExist(timeout: 5), "no K13")
        keep(app, "K13 saved")
    }

    // MARK: - Helpers

    @MainActor
    private func launchedWithRequest(_ scenario: String) -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiDevices", scenario])
        let show = app.buttons["deviceApproval.showNumberButton"]
        XCTAssertTrue(show.waitToExist(timeout: 20), "no request sheet")
        show.tap()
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
