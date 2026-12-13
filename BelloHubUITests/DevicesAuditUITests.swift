//
//  DevicesAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of devices and keys (multi-device step 6, built in W6): Privacy with its devices row (K15), the
/// devices list (K16), one device and the question before removing it (K17, K18), the request sheet on the approving
/// iPhone (K7 to K10), this iPhone without a key once its number expired (K20), the spare key entry (K14), no other
/// device (K22), the notice after a refused request (K21) and the spare key offer (K11, K13). At
/// the largest text size in English and Arabic, with the checks every audit suite runs. K4 with its live number is
/// not audited: `-uiDevices newDevice` approves within a moment, so the screen would change under the audit; K20 is
/// the same screen once the number expired.
@MainActor
final class DevicesAuditUITests: XCTestCase {
    /// Lean by design (W8): the largest text size, in English and Arabic (right to left), one test per screen group.
    /// `TEST_RUNNER_AUDIT_LOCALES` still narrows or widens it.
    private static let locales = ProcessInfo.processInfo.environment["AUDIT_LOCALES"]?
        .split(separator: ",").map(String.init) ?? ["en", "ar"]
    private static let oldDevice = "devices.row.00000000-0000-4000-8000-0000000000b3"

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testDevicesAtLargestSize() throws {
        try auditDevices(largestText: true)
    }

    // MARK: - Walk

    private func auditDevices(largestText: Bool) throws {
        for locale in Self.locales {
            let tag = AuditRun.tag(locale: locale, largestText: largestText)
            try auditList(locale: locale, largestText: largestText, tag: tag)
            try auditSpareKeyOffer(locale: locale, largestText: largestText, tag: tag)
            try auditApproval(locale: locale, largestText: largestText, tag: tag)
            try auditWithoutKey(locale: locale, largestText: largestText, tag: tag)
        }
    }

    /// K15 to K18.
    private func auditList(locale: String, largestText: Bool, tag: String) throws {
        let app = launched("devices", locale: locale, largestText: largestText)
        app.openSettingsRow("more.privacyRow")
        let devicesRow = app.buttons["privacy.devicesRow"]
        XCTAssertTrue(devicesRow.waitToExist(timeout: 10), "\(tag) privacy")
        try audit(app, "\(tag) privacy")
        XCTAssertTrue(app.scrollUntilExists(devicesRow), "\(tag) devices row")
        app.tapButton("privacy.devicesRow")
        let row = app.descendants(matching: .any)[Self.oldDevice].firstMatch
        // At AX5 the old device sits below the fold of a lazy list, which builds no row there until it scrolls.
        XCTAssertTrue(row.waitToExist(timeout: 10) || app.scrollUntilExists(row), "\(tag) devices list")
        try audit(app, "\(tag) devices")
        app.bringIntoView(row)
        row.tap()
        let remove = app.buttons["deviceDetail.removeButton"]
        XCTAssertTrue(remove.waitToExist(timeout: 5), "\(tag) device")
        try audit(app, "\(tag) device")
        if !remove.isHittable { _ = app.scrollUntilExists(remove) }
        remove.tap()
        XCTAssertTrue(app.buttons["deviceDetail.confirmRemoveButton"].waitToExist(timeout: 5), "\(tag) remove question")
        try audit(app, "\(tag) remove question")
        app.terminate()
    }

    /// K11 and K13: Privacy's spare key row offers the key; saved, it says where it is.
    private func auditSpareKeyOffer(locale: String, largestText: Bool, tag: String) throws {
        let app = launched("devices", locale: locale, largestText: largestText)
        app.openSettingsRow("more.privacyRow")
        let keyRow = app.buttons["privacy.recoveryKeyRow"]
        XCTAssertTrue(keyRow.waitToExist(timeout: 10) || app.scrollUntilExists(keyRow), "\(tag) spare key row")
        app.bringIntoView(keyRow)
        keyRow.tap()
        XCTAssertTrue(app.buttons["recoveryKey.saveButton"].waitToExist(timeout: 5), "\(tag) spare key offer")
        try audit(app, "\(tag) spare key offer")
        app.tapButton("recoveryKey.saveButton")
        XCTAssertTrue(app.element("recoveryKey.saved.title").waitToExist(timeout: 5), "\(tag) spare key saved")
        try audit(app, "\(tag) spare key saved")
        app.terminate()
    }

    /// K7 to K10 on the iPhone that approves: the request, its number, approved; then It's not me.
    private func auditApproval(locale: String, largestText: Bool, tag: String) throws {
        var app = launched("approver", locale: locale, largestText: largestText)
        let show = app.buttons["deviceApproval.showNumberButton"]
        XCTAssertTrue(show.waitToExist(timeout: 20), "\(tag) request sheet")
        try audit(app, "\(tag) request")
        show.tap()
        XCTAssertTrue(app.staticTexts["approval.number"].waitToExist(timeout: 15), "\(tag) request number")
        try audit(app, "\(tag) request number")
        app.tapButton("deviceApproval.approveButton")
        XCTAssertTrue(app.element("deviceApproval.approved").waitToExist(timeout: 10), "\(tag) approved")
        try audit(app, "\(tag) approved")
        app.terminate()

        app = launched("approver", locale: locale, largestText: largestText)
        let showAgain = app.buttons["deviceApproval.showNumberButton"]
        XCTAssertTrue(showAgain.waitToExist(timeout: 20), "\(tag) request sheet again")
        showAgain.tap()
        XCTAssertTrue(app.staticTexts["approval.number"].waitToExist(timeout: 15))
        app.tapButton("deviceApproval.notMeButton")
        XCTAssertTrue(app.element("deviceApproval.refused").waitToExist(timeout: 10), "\(tag) refused")
        try audit(app, "\(tag) refused")
        app.terminate()
    }

    /// K20, K14 and K22 on the iPhone without a key; then K21 after a refused request.
    private func auditWithoutKey(locale: String, largestText: Bool, tag: String) throws {
        var app = launched("newDeviceExpired", locale: locale, largestText: largestText)
        let newNumber = app.buttons["deviceAccess.newNumberButton"]
        XCTAssertTrue(newNumber.waitToExist(timeout: 30), "\(tag) number expired")
        try audit(app, "\(tag) number expired")
        let spareKey = app.buttons["deviceAccess.recoveryKeyButton"]
        if !spareKey.isHittable { _ = app.scrollUntilExists(spareKey) }
        spareKey.tap()
        XCTAssertTrue(app.element("recoveryKey.field").waitToExist(timeout: 5), "\(tag) spare key entry")
        try audit(app, "\(tag) spare key entry")
        app.tapButton("recoveryKey.cancelButton")
        let noOther = app.buttons["deviceAccess.noOtherDeviceButton"]
        XCTAssertTrue(noOther.waitToExist(timeout: 5), "\(tag) back on the expired number")
        if !noOther.isHittable { _ = app.scrollUntilExists(noOther) }
        noOther.tap()
        XCTAssertTrue(app.staticTexts["noKey.title"].waitToExist(timeout: 5), "\(tag) no other device")
        try audit(app, "\(tag) no other device")
        let newKey = app.buttons["noKey.newKeyButton"]
        if newKey.waitToExist(timeout: 3) || app.scrollUntilExists(newKey) {
            app.bringIntoView(newKey)
            newKey.tap()
            XCTAssertTrue(app.buttons["noKey.confirmButton"].waitToExist(timeout: 5), "\(tag) new key question")
            try audit(app, "\(tag) new key question")
        }
        app.terminate()

        app = launched("newDeviceRefused", locale: locale, largestText: largestText)
        XCTAssertTrue(app.staticTexts["removedHere.title"].waitToExist(timeout: 30), "\(tag) refused here")
        try audit(app, "\(tag) refused here")
        app.terminate()
    }

    // MARK: - Helpers

    private func launched(_ scenario: String, locale: String, largestText: Bool) -> XCUIApplication {
        XCUIApplication.launchedForUITests(
            locale: locale, largestText: largestText, arguments: ["-uiSeed", "onboarded", "-uiDevices", scenario]
        )
    }

    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        try app.auditAccessibility(screen)
    }
}
