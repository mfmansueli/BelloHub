//
//  FormsShotsUITests.swift
//  BelloHubUITests
//

import XCTest

/// The capture pass of the forms and consents build against its approved canvas
/// (design/prototype/formularios-fluxos-2026-12, approved 2026-12-08): one picture per app screen of the canvas,
/// filed as `<canvas id>-<variant>.png`, in the owner's case: Brazilian Portuguese, dark, at the default text size and
/// at AX3. It proves nothing: a step it cannot reach is written to `missed-forms-<area>.txt` and the walk goes on
/// (`PrototypeWalk`). Skipped unless the folder is set, so no test plan pays for it:
/// TEST_RUNNER_FORMS_SHOTS_DIR=build/shots/forms scripts/test.sh only BelloHubUITests/FormsShotsUITests
/// `TEST_RUNNER_FORMS_SHOTS_VARIANTS=ax3` narrows it to one text size; `TEST_RUNNER_FORMS_SHOTS_LOCALE=en` and
/// `TEST_RUNNER_FORMS_SHOTS_THEME=light` run it in another case (a canvas check in English and light).
@MainActor
final class FormsShotsUITests: XCTestCase {
    struct Variant {
        let name: String
        let textSize: String?
    }

    /// AX3 is `AccessibilityXL` (AX1 M, AX2 L, AX3 XL, AX4 XXL, AX5 XXXL).
    static let allVariants = [
        Variant(name: "default", textSize: nil),
        Variant(name: "ax3", textSize: "UICTContentSizeCategoryAccessibilityXL")
    ]
    static let consentByLinkID = "C0FFEE00-0000-4000-8000-0000000C0001"
    static let signedByLinkID = "C0FFEE00-0000-4000-8000-0000000C0002"
    static let inPersonConsentID = "C0FFEE00-0000-4000-8000-0000000D0001"
    static let inPersonFormID = "C0FFEE00-0000-4000-8000-0000000D0002"
    static let photoFormID = "C0FFEE00-0000-4000-8000-0000000E0001"
    static let newAnswerID = "C0FFEE00-0000-4000-8000-00000000F101"

    private(set) var folder = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
    private var variants = FormsShotsUITests.allVariants
    private(set) var variant = FormsShotsUITests.allVariants[0]
    private var missed: [String] = []

    override func setUp() async throws {
        continueAfterFailure = true
        executionTimeAllowance = 7_200
        let environment = ProcessInfo.processInfo.environment
        guard let path = environment["FORMS_SHOTS_DIR"], !path.isEmpty else {
            throw XCTSkip("set TEST_RUNNER_FORMS_SHOTS_DIR to save the forms capture pass")
        }
        folder = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        if let names = environment["FORMS_SHOTS_VARIANTS"]?.split(separator: ",").map(String.init), !names.isEmpty {
            variants = Self.allVariants.filter { names.contains($0.name) }
        }
    }

    func testRecordDocuments() {
        each {
            walkDocumentsEmpty()
            walkDocumentsDoors()
            walkDocumentsKept()
            walkDocumentsDetails()
            walkDocumentsWaiting()
        }
        finish("record")
    }

    /// The AX3 re-run of the kept documents (A22b, A23a, A23c to A23f, F17) and F16 with the unscored form.
    func testRecordKeptRerun() {
        each {
            walkRecord(["-uiClientMode", "-uiConsentByLink"]) { screen in
                guard addDocument("clientRecord.documents.recordPatchTest", screen) else { return }
                shot("A22b", any: ["patch.saveButton"], screen, timeout: 15)
            }
            walkDocumentsKept()
            walkDocumentsDetails()
            walkUnscoredReview()
        }
        finish("recordRerun")
    }

    func testClientMode() {
        each {
            walkClientModeForm()
            walkClientModeConsent()
            walkClientModePhoto()
            walkClientModeIdle()
        }
        finish("clientMode")
    }

    func testLibrary() {
        each {
            walkLibraryEmpty()
            walkLibrary()
            walkGallery()
            walkEditors()
            walkDetails()
        }
        finish("library")
    }

    func testPaper() {
        each { walkPaper() }
        finish("paper")
    }

    func testCareMoments() {
        each {
            walkBeforeVisit()
            walkAfterVisit()
            walkAppointmentCare()
            walkSuggested()
        }
        finish("care")
    }

    func testAlertsAndStates() {
        each {
            walkAnswersToReview()
            walkReminder()
            walkNewClient()
            walkSendOffline()
        }
        finish("alerts")
    }
}

// MARK: - Helpers

extension FormsShotsUITests {
    /// The file name of a picture: the canvas id, then the variant.
    func code(_ id: String) -> String {
        "\(id)-\(variant.name)"
    }

    func each(_ body: () -> Void) {
        for next in variants {
            variant = next
            body()
        }
    }

    /// One launch in the owner's case (pt-BR, dark, the variant's text size, unless the environment names another)
    /// and its steps.
    func walk(_ arguments: [String], _ steps: (PrototypeWalk) -> Void) {
        let environment = ProcessInfo.processInfo.environment
        let theme = environment["FORMS_SHOTS_THEME"] == "light" ? [] : ["-uiDark"]
        let app = XCUIApplication.launchedForUITests(
            locale: environment["FORMS_SHOTS_LOCALE"] ?? "pt-BR", textSize: variant.textSize,
            arguments: arguments + theme
        )
        let screen = PrototypeWalk(app: app, folder: folder)
        steps(screen)
        app.terminate()
        missed += screen.missed.map { "[\(variant.name)] \($0)" }
    }

    /// Ana Costa's record (the first client of the seed), on Documents.
    func walkRecord(_ arguments: [String], _ steps: (PrototypeWalk) -> Void) {
        walk(["-uiSeed", "clientWithHealth", "-uiPlan", "active"] + arguments) { screen in
            guard screen.tab(1), screen.tap(screen.app.clientRows.firstMatch, named: "client row"),
                  screen.waits("clientProfile.name"), openDocuments(screen) else { return }
            steps(screen)
        }
    }

    /// Documents is the fourth part of the record's switch, which sits below the fold at AX3.
    @discardableResult
    func openDocuments(_ screen: PrototypeWalk) -> Bool {
        let app = screen.app
        let sections = app.descendants(matching: .any).matching(identifier: "clientRecord.sections").firstMatch
        if app.scrollUntilExists(sections) { app.bringIntoView(sections) }
        screen.strayed()
        app.showRecordSection(3)
        return screen.waits("clientRecord.documents", timeout: 15)
    }

    /// Add on Documents, then one of its choices.
    @discardableResult
    func addDocument(_ choice: String?, _ screen: PrototypeWalk) -> Bool {
        guard screen.tap("clientRecord.documents.add") else { return false }
        let item = addItem(choice ?? "clientRecord.documents.sendForm", screen)
        guard item.waitToExist(timeout: 8) else {
            screen.miss("no \(choice ?? "Add menu")")
            return false
        }
        guard let choice else { return true }
        // Add is a native menu (D304): its last items sit below the fold at AX3.
        for _ in 0 ..< 2 where !item.waitToBeHittable(timeout: 3) {
            screen.app.collectionViews.firstMatch.swipeUp()
        }
        return screen.tap(item, named: choice)
    }

    /// One item of Add's native menu, which reads by its words, not its identifier: pt-BR, or English.
    func addItem(_ choice: String, _ screen: PrototypeWalk) -> XCUIElement {
        screen.app.menuItem(choice, labels: Self.addLabels[choice] ?? [choice])
    }

    static let addLabels = [
        "clientRecord.documents.sendForm": ["Enviar formulário", "Send form"],
        "clientRecord.documents.askSignature": ["Pedir assinatura", "Ask for a signature"],
        "clientRecord.documents.fillForm": ["Preencher um formulário", "Fill in a form"],
        "clientRecord.documents.signConsent": ["Assinar um consentimento", "Sign a consent"],
        "clientRecord.documents.addConsent": ["Papel assinado", "Signed paper"],
        "clientRecord.documents.addFile": ["Arquivo", "File"],
        "clientRecord.documents.recordPatchTest": ["Teste de alergia", "Patch test"]
    ]

    /// Saves the screen once any of these elements is there.
    @discardableResult
    func shot(_ id: String, any identifiers: [String], _ screen: PrototypeWalk, timeout: TimeInterval = 10) -> Bool {
        let element = screen.app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier IN %@", identifiers)).firstMatch
        return screen.shot(code(id), element, named: identifiers.joined(separator: "|"), timeout: timeout)
    }

    /// Forms and consents, from More.
    @discardableResult
    func openForms(_ screen: PrototypeWalk) -> Bool {
        screen.settings("more.formsRow") && screen.waits("forms.scroll", timeout: 15)
    }

    func finish(_ area: String) {
        let text = missed.isEmpty ? "nothing missed" : missed.joined(separator: "\n")
        missed = []
        let file = folder.appendingPathComponent("missed-forms-\(area).txt")
        try? text.write(to: file, atomically: true, encoding: .utf8)
    }
}
