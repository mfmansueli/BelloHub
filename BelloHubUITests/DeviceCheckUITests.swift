//
//  DeviceCheckUITests.swift
//  BelloHubUITests
//

import XCTest

/// The real app on a real iPhone, on the professional's own signed-in workspace: no `-uiTesting`, so the real vault,
/// session, server and notifications are used. It walks every tab and every screen of More and keeps a screenshot of
/// each, so a person can see how the app behaves on the phone. Run it with `scripts/test.sh device "<iPhone name>"`.
///
/// It skips on a simulator (the other UI tests cover the seeded states there) and when the phone is not signed in.
/// A cold launch is locked by Face ID, which XCUITest cannot answer on a real iPhone: keep the phone in front of you
/// for the first seconds, or turn the lock off in More > Privacy for the run.
///
/// Only `testANewClientAndHerFirstVisit` writes, and only when the run asks for it (`BELLO_DEVICE_WRITES=1`, which
/// `scripts/test.sh device --writes` sets): it adds one client named "Teste iPhone" and one visit for her, which uses
/// one of the free client registrations of that account.
@MainActor
final class DeviceCheckUITests: XCTestCase {
    /// The rows of More that open a screen; Lock now and Sign out are left alone on purpose.
    private let moreRows = [
        "more.accountRow", "more.planRow", "more.servicesRow", "more.availabilityRow", "more.bookingPageRow",
        "more.quickRepliesRow", "more.notificationsRow", "more.privacyRow", "more.tagsRow", "more.recordFieldsRow",
        "more.formsRow", "more.productsRow", "more.credentialsRow", "more.personalizationRow", "more.integrationsRow",
        "more.helpRow"
    ]

    override func setUp() async throws {
        continueAfterFailure = true
        #if targetEnvironment(simulator)
        throw XCTSkip("Real iPhone only: the simulator runs the seeded UI tests instead.")
        #endif
    }

    func testHerWorkspaceOpensOnHome() throws {
        let started = Date()
        let app = try launchSignedIn()
        let seconds = Date().timeIntervalSince(started)
        keep(app, "01 Home")
        attach("Launch to Home (unlock included): \(String(format: "%.1f", seconds)) s")
        XCTAssertTrue(app.tabBars.firstMatch.exists, "no tab bar on Home")
    }

    func testEveryTabOpensWithItsNextStep() throws {
        let app = try launchSignedIn()
        let tabs = [
            TabCheck(name: "Home", anchors: ["home.greeting"]),
            TabCheck(name: "Clients", anchors: ["clients.addButton", "clients.empty", "clients.list"]),
            TabCheck(name: "Calendar", anchors: ["calendar.toolbar.new", "calendar.newButton", "calendar.modePicker"]),
            TabCheck(name: "Alerts", anchors: ["alerts.empty", "alerts.section.attention", "alerts.section.requests",
                                               "alerts.section.comingUp", "alerts.section.activity"]),
            TabCheck(name: "More", anchors: ["more.accountRow", "more.profileCard"])
        ]
        for (position, check) in tabs.enumerated() {
            app.tab(position).tap()
            let found = waitForAny(check.anchors, in: app, timeout: 10)
            keep(app, String(format: "02.%d %@", position, check.name))
            XCTAssertNotNil(found, "\(check.name) showed none of \(check.anchors)")
        }
    }

    func testEveryScreenOfMoreOpensAndComesBack() throws {
        let app = try launchSignedIn()
        app.tab(4).tap()
        XCTAssertTrue(app.buttons["more.accountRow"].waitToExist(timeout: 10), "no More")
        keep(app, "03.00 More")
        for (index, row) in moreRows.enumerated() {
            app.tab(4).tap()
            let button = app.buttons[row]
            guard app.scrollUntilExists(button) else {
                attach("\(row): not on More (hidden in v1 or not offered)")
                continue
            }
            button.tap()
            sleepless(app)
            keep(app, String(format: "03.%02d %@", index + 1, row))
            leave(app)
            XCTAssertTrue(app.tabBars.firstMatch.waitToExist(timeout: 10), "\(row) left no way back")
        }
    }

    func testTheBookingPageSaysWhatIsMissing() throws {
        let app = try launchSignedIn()
        app.tab(4).tap()
        XCTAssertTrue(app.buttons["more.bookingPageRow"].waitToExist(timeout: 10))
        app.tapButton("more.bookingPageRow")
        sleepless(app)
        keep(app, "04.1 Booking page")
        app.swipeUp()
        keep(app, "04.2 Booking page, further down")
        app.swipeUp()
        keep(app, "04.3 Booking page, bottom")
    }

    func testANewClientAndHerFirstVisit() throws {
        guard ProcessInfo.processInfo.environment["BELLO_DEVICE_WRITES"] == "1" else {
            throw XCTSkip("Writes only when asked: scripts/test.sh device --writes")
        }
        let app = try launchSignedIn()
        // The time makes each run's client and phone distinct; a +1 415 555 number is valid in every region.
        let digits = String(format: "%04d", Calendar.current.component(.hour, from: Date()) * 100
            + Calendar.current.component(.minute, from: Date()))
        let name = "Teste iPhone \(digits)"
        let phone = "+1415555\(digits)"

        app.openClientsTab()
        app.tapButton("clients.addButton")
        keep(app, "05.1 New client")
        app.type(name, intoField: "newClient.nameField")
        app.type(phone, intoField: "newClient.phoneField")
        app.type(phone, intoField: "newClient.confirmPhoneField")
        keep(app, "05.2 New client filled in")
        app.tapButton("newClient.saveButton")
        let profile = app.staticTexts["clientProfile.name"]
        XCTAssertTrue(profile.waitToExist(timeout: 10), "the new client did not save")
        keep(app, "05.3 Her profile")

        app.tab(2).tap()
        let new = waitForAny(["calendar.toolbar.new", "calendar.newButton"], in: app, timeout: 10)
        XCTAssertNotNil(new, "no New appointment on Calendar")
        guard let new else { return }
        app.tapButton(new)
        XCTAssertTrue(app.element("newAppointment.confirmButton").waitToExist(timeout: 10))
        keep(app, "05.4 New appointment")
        // Client and service are rows that push their lists (D108); the client list's search finds her.
        app.tapButton("newAppointment.clientRow")
        let search = app.searchFields.firstMatch
        if search.waitToExist(timeout: 3) {
            search.tap()
            search.typeText(name)
        }
        app.tapButton("newAppointment.client.0")
        app.tapButton("newAppointment.serviceRow")
        if app.buttons["newAppointment.service.0"].waitToExist(timeout: 5) {
            app.tapButton("newAppointment.service.0")
        } else {
            keep(app, "05.5 No service to book")
            XCTFail("no active service to book: the setup should have left one")
            return
        }
        keep(app, "05.5 Client and service chosen")
        let confirm = app.buttons["newAppointment.confirmButton"]
        app.scrollAboveBottomBar(confirm)
        XCTAssertTrue(confirm.isEnabled, "Book stays off with a client and a service chosen")
        confirm.tap()
        let booked = app.element("newAppointment.booked.title")
        XCTAssertTrue(booked.waitToExist(timeout: 15), "the visit was not booked")
        keep(app, "05.6 Booked")
        if app.buttons["newAppointment.booked.doneButton"].exists { app.tapButton("newAppointment.booked.doneButton") }
        sleepless(app)
        keep(app, "05.7 Calendar after booking")
    }

    // MARK: - Helpers

    /// A tab, by its place in the system tab bar, and what shows when it opened.
    private struct TabCheck {
        let name: String
        let anchors: [String]
    }

    /// Launches the installed app as she uses it and waits for Home, through the Face ID lock if it shows.
    private func launchSignedIn() throws -> XCUIApplication {
        let app = XCUIApplication()
        app.launch()
        if app.staticTexts["home.greeting"].waitToExist(timeout: 8) { return app }
        if app.staticTexts["locked.title"].exists {
            keep(app, "00 Locked")
            if app.buttons["locked.unlockButton"].exists { app.buttons["locked.unlockButton"].tap() }
            if app.staticTexts["home.greeting"].waitToExist(timeout: 45) { return app }
            throw XCTSkip("Still locked: look at the iPhone for Face ID, or turn the lock off in More > Privacy.")
        }
        keep(app, "00 Not on Home")
        throw XCTSkip("Not signed in to a set-up workspace on this iPhone.")
    }

    /// The first of these identifiers that shows within the timeout.
    private func waitForAny(_ identifiers: [String], in app: XCUIApplication, timeout: TimeInterval) -> String? {
        let shows = NSPredicate { _, _ in identifiers.contains { app.element($0).exists } }
        _ = XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: shows, object: nil)], timeout: timeout)
        return identifiers.first { app.element($0).exists }
    }

    /// Lets a pushed screen or sheet settle without a fixed sleep: waits for the app to go idle.
    private func sleepless(_ app: XCUIApplication) {
        _ = app.navigationBars.firstMatch.waitToExist(timeout: 5)
    }

    /// Back to More from a pushed screen (its back button) or a sheet (swiped down). The phone may be in any of the
    /// fourteen languages, so nothing here is found by its text.
    private func leave(_ app: XCUIApplication) {
        if app.tabBars.firstMatch.isHittable {
            let back = app.navigationBars.buttons.element(boundBy: 0)
            if back.exists, back.isHittable { back.tap() }
            return
        }
        for _ in 0..<2 where !app.tabBars.firstMatch.isHittable {
            app.swipeDown(velocity: .fast)
            _ = app.tabBars.firstMatch.waitToExist(timeout: 2)
        }
        let back = app.navigationBars.buttons.element(boundBy: 0)
        if app.tabBars.firstMatch.isHittable, back.exists, back.isHittable { back.tap() }
    }

    /// A screenshot kept in the result bundle, named so the files sort in walking order.
    private func keep(_ app: XCUIApplication, _ name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    private func attach(_ text: String) {
        let note = XCTAttachment(string: text)
        note.name = "note"
        note.lifetime = .keepAlways
        add(note)
    }
}
