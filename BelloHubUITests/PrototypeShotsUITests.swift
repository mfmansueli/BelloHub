//
//  PrototypeShotsUITests.swift
//  BelloHubUITests
//

import XCTest

/// Every screen of the standard prototype page (design/prototype/app): one picture per code of its catalog.json, in
/// Brazilian Portuguese, light, at the default text size (a few are dark, and the setup's nine lists are also in
/// English). `scripts/prototype.sh app` runs it and rebuilds the page:
/// TEST_RUNNER_PROTOTYPE_DIR=<folder> scripts/test.sh only BelloHubUITests/PrototypeShotsUITests
/// A canvas check runs the same walks in another case: `TEST_RUNNER_PROTOTYPE_LOCALE=en` changes the language and
/// `TEST_RUNNER_PROTOTYPE_THEME=dark` makes every launch dark (the approved canvases draw pt-BR dark).
///
/// It proves nothing: a step it cannot reach is written to `missed-<area>.txt` in the same folder and the walk goes
/// on, so one run keeps every picture it can. Skipped unless the folder is set.
@MainActor
class PrototypeShotsUITests: XCTestCase {
    static let locale = ProcessInfo.processInfo.environment["PROTOTYPE_LOCALE"] ?? "pt-BR"
    static let isDark = ProcessInfo.processInfo.environment["PROTOTYPE_THEME"] == "dark"
    static let treatmentFlow = [
        "-uiSeed", "clientWithHealth", "-uiRoute", "treatmentFlow", "-uiTreatmentFlow", "-uiCamera", "scripted"
    ]
    static let appointments = ["-uiSeed", "appointments", "-uiRoute", "appointments"]
    static let home = ["-uiSeed", "onboarded", "-uiHome"]
    static let more = ["-uiSeed", "onboarded"]

    private var folder = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    private var missed: [String] = []
    private var links: [PrototypeLink] = []

    override func setUp() async throws {
        continueAfterFailure = true
        executionTimeAllowance = 7_200
        guard let path = ProcessInfo.processInfo.environment["PROTOTYPE_DIR"], !path.isEmpty else {
            throw XCTSkip("set TEST_RUNNER_PROTOTYPE_DIR to save the prototype's pictures")
        }
        folder = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    func testEntry() {
        walkEntryChoices()
        walkEntry()
        walkLock()
        finish("EN-entry")
    }

    func testSetupServices() {
        walkSetupServices()
        walkSetupCountry()
        walkSetupLists()
        finish("EN-services")
    }

    func testAccount() {
        walkAccount()
        walkAccountPhoto()
        walkAccountDeletion()
        finish("EN-account")
    }

    func testHome() {
        walkHome()
        walkHomeNotices()
        walkFollowUps()
        finish("IN")
    }

    func testCalendar() {
        walkCalendar()
        walkBlockedTime()
        walkEmptyDays()
        finish("AG")
    }

    func testAppointments() {
        walkNewAppointment()
        walkNewAppointmentOptions()
        walkBooking()
        walkAppointment()
        walkAppointmentChanges()
        walkMissedAppointment()
        walkLinkAppointment()
        walkCalendarVisit()
        finish("AD")
    }

    func testClients() {
        walkClientList()
        walkNewClient()
        walkEditClient()
        walkImport()
        finish("CL")
    }

    func testClientRecord() {
        walkRecord()
        walkRecordPhotos()
        walkRecordMenu()
        walkVisitDetail()
        walkCorrection()
        walkHealth()
        finish("FC")
    }

    func testBeforeTheVisit() {
        walkBeforeVisit()
        walkBeforeVisitStates()
        finish("AD-before")
    }

    func testAboutClient() {
        walkAbout()
        walkNewFieldInRecord()
        walkFieldStates()
        walkRememberedVisits()
        finish("FC-about")
    }

    func testOtherClients() {
        walkOtherClients()
        finish("CL-others")
    }

    func testVisitForm() {
        walkVisitForm()
        walkVisitSaved()
        walkVisitReaction()
        walkVisitFromRecord()
        walkVisitNewField()
        walkVisitStates()
        walkRemember()
        finish("RA")
    }

    func testCameraAndPosts() {
        walkCamera()
        walkVisitPhotos()
        walkPost()
        walkPostFromRecord()
        walkPostSaving()
        finish("FT")
    }

    func testForms() {
        walkFormLibrary()
        walkFormBuilder()
        walkFormSend()
        finish("FO")
    }

    func testFormPages() {
        walkFormDrafts()
        walkFormPageMenu()
        walkFormAnswersAndLinks()
        walkFormLinkStates()
        walkFormPoints()
        walkFormTest()
        finish("FO-pages")
    }

    func testFormSending() {
        walkFormSendFromPage()
        walkFormSendFromRecord()
        walkFormsWithoutPro()
        finish("FO-sending")
    }

    func testFormAnswers() {
        walkFormNews()
        walkFormReview()
        walkFormReviewFilter()
        walkFormReviewStates()
        walkFormRemember()
        walkFormRememberStates()
        walkFormsDark()
        finish("FO-answers")
    }

    func testAlerts() {
        walkAlertsList()
        walkBookingRequest()
        walkRescheduleAndWaitlist()
        walkMailbox()
        finish("AL")
    }

    func testMoreBookingPage() {
        walkBookingPage()
        finish("MA-booking")
    }

    func testMoreBusiness() {
        walkShareLink()
        walkWorkplaceAndPolicies()
        walkServices()
        walkAvailability()
        walkMessages()
        finish("MA-business")
    }

    func testMoreClients() {
        walkRecordFields()
        walkFieldEditing()
        walkSavedAnswers()
        walkTagsAndProducts()
        walkCredentials()
        finish("MA-clients")
    }

    func testMoreSettings() {
        walkMoreTab()
        walkPlan()
        walkPrivacy()
        walkLanguage()
        walkLanguageChoices()
        walkHelp()
        finish("MA-settings")
    }
}

// MARK: - Helpers

extension PrototypeShotsUITests {
    /// One launch of the app and its steps; what it missed is kept for `finish`.
    func walk(
        _ arguments: [String], environment: [String: String] = [:], locale: String = PrototypeShotsUITests.locale,
        _ steps: (PrototypeWalk) -> Void
    ) {
        let theme = Self.isDark && !arguments.contains("-uiDark") ? ["-uiDark"] : []
        let app = XCUIApplication.launchedForUITests(
            locale: locale, arguments: arguments + theme, environment: environment
        )
        let walk = PrototypeWalk(app: app, folder: folder)
        steps(walk)
        app.terminate()
        missed += walk.missed
        links += walk.links
    }

    /// Ana Costa's record, from the Clients tab.
    func walkProfile(_ arguments: [String] = [], _ steps: (PrototypeWalk) -> Void) {
        walk(["-uiSeed", "clientWithHealth", "-uiRecords"] + arguments) { screen in
            guard screen.tab(1), screen.tap(screen.app.clientRows.firstMatch, named: "client row"),
                  screen.waits("clientProfile.name") else { return }
            steps(screen)
        }
    }

    /// The visit form, opened directly.
    func walkVisit(_ arguments: [String] = [], _ steps: (PrototypeWalk) -> Void) {
        walk(Self.treatmentFlow + arguments) { screen in
            guard screen.waits("treatmentFlow.form", timeout: 30) else { return }
            steps(screen)
        }
    }

    /// Writes down what the area's walks missed, in the folder and as a note of the run.
    func finish(_ area: String) {
        if let learned = try? JSONEncoder().encode(links) {
            try? learned.write(to: folder.appendingPathComponent("links-\(area).json"))
        }
        links = []
        let text = missed.isEmpty ? "nothing missed" : missed.joined(separator: "\n")
        missed = []
        keepNote(text, named: "missed-\(area)")
        try? text.write(to: folder.appendingPathComponent("missed-\(area).txt"), atomically: true, encoding: .utf8)
    }
}
