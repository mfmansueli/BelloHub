//
//  SiteShotsUITests.swift
//  BelloHubUITests
//

import XCTest

/// The pictures of Bello Hub's page on the Appolium Labs site (AppoliumLabs/site-bello, `src/bello/screens/`): one
/// screen per place on the page, in one language, with the prototype walks' seeds (PrototypeShotsUITests). It proves
/// nothing: a step it cannot reach is written to `missed-site.txt` and the walk goes on. Skipped unless the folder is
/// set; with several localizations, each gets its own subfolder:
/// TEST_RUNNER_PROTOTYPE_DIR=<folder> TEST_RUNNER_PROTOTYPE_LOCALE=<localization>[,<localization>…]
/// TEST_RUNNER_PROTOTYPE_THEME=dark scripts/test.sh only BelloHubUITests/SiteShotsUITests
@MainActor
final class SiteShotsUITests: XCTestCase {
    private static let environment = ProcessInfo.processInfo.environment
    private static let locales = (environment["PROTOTYPE_LOCALE"] ?? "en").split(separator: ",").map(String.init)
    private static let theme = environment["PROTOTYPE_THEME"] == "dark" ? ["-uiDark"] : []
    private static let home = ["-uiSeed", "onboarded", "-uiHome"]
    private static let inbox = ["-uiSeed", "onboarded", "-uiInbox", "fixtures"]

    private var root = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    private var folder = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    private var locale = "en"
    private var missed: [String] = []

    override func setUp() async throws {
        continueAfterFailure = true
        executionTimeAllowance = 7_200
        guard let path = Self.environment["PROTOTYPE_DIR"], !path.isEmpty else {
            throw XCTSkip("set TEST_RUNNER_PROTOTYPE_DIR to save the site's pictures")
        }
        root = URL(fileURLWithPath: path, isDirectory: true)
    }

    func testSitePictures() throws {
        for locale in Self.locales {
            self.locale = locale
            folder = Self.locales.count > 1 ? root.appendingPathComponent(locale, isDirectory: true) : root
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            pictures()
        }
    }

    private func pictures() {
        walk(Self.home) { $0.shot("home", "home.next") }
        walk(["-uiSeed", "clients", "-uiCalendar", "-uiTab", "calendar", "-uiCalendarVisits"]) { screen in
            screen.waits("calendar.modePicker")
            screen.shot("calendar", screen.app.calendarVisits.firstMatch, named: "a visit")
        }
        walk(Self.inbox) { screen in
            screen.tab(3)
            screen.tap("alerts.request.req-ana", timeout: 20)
            screen.shot("request", "bookingRequest.reason")
        }
        walk(["-uiSeed", "clientWithHealth", "-uiRecords", "-uiRecordPhotos"]) { screen in
            guard screen.tab(1), screen.tap(screen.app.clientRows.firstMatch, named: "client row") else { return }
            screen.shot("record", "clientProfile.name")
            screen.swipeDown()
            let sections = screen.app.element("clientRecord.sections")
            if screen.app.scrollUntilExists(sections, limit: 6) { screen.app.bringIntoView(sections) }
            screen.segment("clientRecord.sections", 2)
            screen.shot("record-about", "clientRecord.info")
        }
        visitPictures()
        formsAndSending()
        walk(Self.home) { screen in
            screen.settings("more.privacyRow")
            screen.shot("privacy", "privacy.icloudRow")
        }
        finish()
    }
}

// MARK: - Helpers

extension SiteShotsUITests {
    /// The visit form with two photos taken, and the before-and-after post.
    private func visitPictures() {
        let visit = [
            "-uiSeed", "clientWithHealth", "-uiRoute", "treatmentFlow", "-uiTreatmentFlow", "-uiCamera", "scripted"
        ]
        walk(visit) { screen in
            guard screen.waits("treatmentFlow.form", timeout: 30) else { return }
            screen.shot("visit", "treatmentFlow.form")
            screen.app.takeScriptedVisitPhoto()
            screen.app.takeScriptedVisitPhoto()
            screen.strayed()
            screen.shot("visit-photos", screen.app.element(withPrefix: "treatmentFlow.photos.row."), named: "a photo")
        }
        let post = ["-uiSeed", "clientWithHealth", "-uiRoute", "photoPost", "-uiPostPhotos", "2", "-uiFaces", "found"]
        walk(post) { $0.shot("post", "photoPost.shareButton", timeout: 30) }
    }

    /// Forms and consents with the boards' forms, and the To send list with its four messages.
    private func formsAndSending() {
        walk(Self.home + ["-uiPlan", "active", "-uiFormBoards", "-uiInbox", "fixtures"]) { screen in
            guard screen.waits("home.greeting", timeout: 20), screen.settings("more.formsRow") else { return }
            screen.shot("forms", "forms.scroll")
        }
        walk(["-uiSeed", "onboarded", "-uiRoute", "formTemplates"]) { screen in
            screen.shot("health-form", "formTemplates.section.questions", timeout: 20)
        }
        walk(["-uiSeed", "onboarded", "-uiTab", "alerts", "-uiSendQueue", "-uiHome"]) { screen in
            screen.shot("tosend", "alerts.sendQueue", timeout: 20)
            screen.tap("alerts.sendQueue.seeAll")
            screen.shot("tosend-all", "sendQueue.screen")
        }
    }

    private func walk(_ arguments: [String], _ steps: (PrototypeWalk) -> Void) {
        let app = XCUIApplication.launchedForUITests(locale: locale, arguments: arguments + Self.theme)
        let walk = PrototypeWalk(app: app, folder: folder)
        steps(walk)
        app.terminate()
        missed += walk.missed
    }

    private func finish() {
        let text = missed.isEmpty ? "nothing missed" : missed.joined(separator: "\n")
        try? text.write(to: folder.appendingPathComponent("missed-site.txt"), atomically: true, encoding: .utf8)
    }
}
