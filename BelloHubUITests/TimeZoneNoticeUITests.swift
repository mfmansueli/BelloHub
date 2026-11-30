//
//  TimeZoneNoticeUITests.swift
//  BelloHubUITests
//

import XCTest

/// tz-mismatch-notice: the business is in São Paulo (the seed) and the iPhone somewhere else (`TZ`). Home and Calendar
/// say so with one quiet row whose menu holds the choices (D125), and nothing changes until she taps. (Whether the
/// region note applies is `TimeZoneNoticeViewModelTests`'; in the menu it is a section title.)
@MainActor
final class TimeZoneNoticeUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testHomeNamesBothZonesAndUsesTheIPhoneZone() {
        let app = XCUIApplication.launchedWithPhoneZone("Europe/Rome", locale: "en")
        let message = app.element("home.timeZoneNotice")
        XCTAssertTrue(message.waitToExist(timeout: 10), "no time-zone notice on Home")
        XCTAssertTrue(message.label.contains("Rome"), "VoiceOver hears the iPhone's zone: \(message.label)")
        XCTAssertTrue(message.label.contains("São Paulo"), "VoiceOver hears the business zone: \(message.label)")

        message.tap()
        let usePhone = app.menuItem("home.timeZoneNotice.usePhone", englishLabel: "Use my iPhone's time zone")
        XCTAssertTrue(usePhone.waitToExist(timeout: 5), "the choices did not open")
        usePhone.tap()

        XCTAssertTrue(message.waitToVanish(timeout: 10), "the notice stays after the zone changed")
        app.openCalendarTab()
        XCTAssertFalse(app.element("calendar.timeZoneNotice").exists, "Calendar still reports a difference")
    }

    func testKeepItHidesTheNoticeOnHomeAndCalendar() {
        let app = XCUIApplication.launchedWithPhoneZone("Asia/Tokyo", locale: "en")
        let notice = app.element("home.timeZoneNotice")
        XCTAssertTrue(notice.waitToExist(timeout: 10), "no time-zone notice on Home")

        notice.tap()
        let keep = app.menuItem("home.timeZoneNotice.keep", englishLabel: "Keep it")
        XCTAssertTrue(keep.waitToExist(timeout: 5), "the choices did not open")
        keep.tap()

        XCTAssertTrue(notice.waitToVanish(timeout: 10), "Keep it did not hide the notice")
        app.openCalendarTab()
        XCTAssertFalse(app.element("calendar.timeZoneNotice").exists, "Calendar asks again after Keep it")
    }

    func testCalendarRowOffersTheChoicesAndOpensLanguageAndRegion() {
        let app = XCUIApplication.launchedWithPhoneZone("Europe/Rome", tab: "calendar", locale: "en")
        let row = app.element("calendar.timeZoneNotice")
        XCTAssertTrue(row.waitToExist(timeout: 10), "no time-zone row on Calendar")
        XCTAssertTrue(row.label.contains("São Paulo") && row.label.contains("Rome"), row.label)

        row.tap()
        let link = app.menuItem("calendar.timeZoneNotice.languageRegion", englishLabel: "Language and region")
        XCTAssertTrue(link.waitToExist(timeout: 5), "the choices did not open")
        XCTAssertTrue(
            app.menuItem("calendar.timeZoneNotice.usePhone", englishLabel: "Use my iPhone's time zone").exists
        )
        link.tap()

        XCTAssertTrue(
            app.buttons["languageRegion.saveButton"].waitToExist(timeout: 10), "Language and region did not open"
        )
    }

    func testTheSameHourInAnotherZoneSaysNothing() {
        // Buenos Aires shows the same hour as São Paulo all year: a different id alone is not worth a notice.
        let app = XCUIApplication.launchedWithPhoneZone("America/Argentina/Buenos_Aires")
        XCTAssertTrue(app.element("home.date").waitToExist(timeout: 5))
        XCTAssertFalse(app.element("home.timeZoneNotice").waitToExist(timeout: 2), "a notice for the same hour")
    }
}
