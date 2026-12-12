//
//  PrototypeShotsUITests+TrackC1.swift
//  BelloHubUITests
//

import XCTest

/// Track C1's boards (W4): Documents in two parts and what it opens (CV-DO1–DO8), the one answer page and its Keep on
/// record sheet (CV-RE1–RE4) and About's list sheets (CV-SO3, CV-SO4), seeded by `-uiDocuments`, `-uiHealthForms`,
/// `-uiConsentByLink` and `-uiClientRecord`, for the capture pass against the canvas. A23a, F7, F16 and A19 are the
/// forms capture pass's (`FormsShotsUITests`).
extension PrototypeShotsUITests {
    func testTrackC1Boards() {
        walkDocumentsBoards()
        walkDocumentStates()
        walkKeptDocuments()
        walkAnswerBoards()
        walkAboutListBoards()
        finish("track-c1")
    }

    private func walkDocumentsBoards() {
        walkProfile(["-uiDocuments", "-uiHealthForms"]) { screen in
            showSection(screen, 3)
            screen.shot("CV-DO1", "clientRecord.documents")
            screen.tap("clientRecord.documents.add")
            screen.shot("CV-DO2", "clientRecord.documents.fromPaper")
        }
        walkProfile { screen in
            showSection(screen, 3)
            screen.shot("CV-DO3", "clientRecord.documents")
        }
        // Export sits under what she keeps, so the empty record has none.
        walkProfile(["-uiDocuments", "-uiHealthForms"]) { screen in
            showSection(screen, 3)
            screen.tap("clientRecord.documents.export")
            screen.shot("CV-DO8", "exportRecord.form")
        }
    }

    private func walkDocumentStates() {
        walkProfile([Self.clientRecord, "papersSlow"]) { screen in
            showSection(screen, 3)
            screen.shot("CV-DO4-loading", "clientRecord.documents.loading", timeout: 3)
        }
        walkProfile([Self.clientRecord, "papersFail"]) { screen in
            showSection(screen, 3)
            screen.shot("CV-DO4", "clientRecord.documents.error")
        }
    }

    private func walkKeptDocuments() {
        let opens = [
            ("CV-DO5", "clientRecord.documents.file.\(Self.keptFileID)"),
            ("CV-DO6", "clientRecord.documents.patchTest.\(Self.keptTestID)")
        ]
        for (code, row) in opens {
            walkProfile(["-uiDocuments"]) { screen in
                showSection(screen, 3)
                guard screen.app.scrollUntilExists(screen.app.buttons[row], limit: 8) else {
                    return screen.miss("\(code): no row \(row)")
                }
                screen.tap(row)
                screen.shot(code, "documentDetail.close")
            }
        }
        walkProfile(["-uiConsentByLink"]) { screen in
            showSection(screen, 3)
            let row = "clientRecord.documents.consent.\(Self.signedConsentID)"
            guard screen.app.scrollUntilExists(screen.app.buttons[row], limit: 8) else {
                return screen.miss("CV-DO7: no signed consent")
            }
            screen.tap(row)
            screen.shot("CV-DO7", "consentCopy.close", timeout: 15)
        }
    }

    private func walkAnswerBoards() {
        walkProfile(["-uiHealthForms"]) { screen in
            showSection(screen, 3)
            let row = "clientRecord.documents.form.\(Self.adultFormID)"
            guard screen.app.scrollUntilExists(screen.app.buttons[row], limit: 8) else {
                return screen.miss("CV-RE1: no health form")
            }
            screen.tap(row)
            screen.shot("CV-RE1", "healthAnswer.header", timeout: 15)
            screen.tap("healthAnswer.keepAllergies")
            screen.shot("CV-RE3", "keepOnRecord.sheet")
        }
        walk(["-uiSeed", "clientWithHealth", "-uiHealthForms", "-uiRoute", "healthAnswer", Self.clientRecord,
              "papersFail"]) { screen in
            screen.shot("CV-RE4", "healthAnswer.error", timeout: 15)
        }
        walkFormPage { screen in
            guard openFormAnswer(screen) else { return }
            screen.shot("CV-RE2", "formReview.header")
        }
    }

    private func walkAboutListBoards() {
        // The boards' Marina has allergies on About; the record seed's client has none.
        walkDay("line") { screen in
            guard openPerson("Marina", screen) else { return }
            showSection(screen, 2)
            screen.tap("clientProfile.knowledge.allergies")
            screen.shot("CV-SO3", "clientKnowledge.sheet.allergies")
        }
        walkDay("line", ["-uiVaultWrites", "failClient"]) { screen in
            guard openPerson("Marina", screen) else { return }
            showSection(screen, 2)
            screen.tap("clientProfile.knowledge.allergies")
            guard screen.tap(prefix: "clientKnowledge.chip.allergies.") else { return }
            screen.tap("clientKnowledge.saveButton")
            screen.shot("CV-SO4", "clientKnowledge.error")
        }
    }

    private static let clientRecord = "-uiClientRecord"
    private static let keptFileID = "C0FFEE00-0000-4000-8000-0000000D0003"
    private static let keptTestID = "C0FFEE00-0000-4000-8000-0000000D0002"
    private static let signedConsentID = "C0FFEE00-0000-4000-8000-0000000C0002"
    private static let adultFormID = "C0FFEE00-0000-4000-8000-00000000B001"
}
