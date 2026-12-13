//
//  PrototypeShotsUITests+TrackB.swift
//  BelloHubUITests
//

import XCTest

/// Track B's boards (W3): the dictation (CV-DT1–DT9), What to record (More items 19–26, MR-C*, MR-S1, MR-O10) and the
/// client forms (CV-CL3, CV-CL4), seeded by `-uiVoice` and `-uiRecordSetup`, for the capture pass against the canvas.
extension PrototypeShotsUITests {
    func testTrackBBoards() {
        walkDictation()
        walkDictationReview()
        walkWhatToRecord()
        walkClientForms()
        finish("track-b")
    }

    private func walkDictation() {
        walkVisit(["-uiVoice", "denied"]) { screen in
            screen.tap("treatmentFlow.register.voiceButton")
            screen.shot("CV-DT1", "treatmentFlow.register.micSettingsButton")
        }
        walkVisit(["-uiVoice", "silent"]) { screen in
            screen.tap("treatmentFlow.register.voiceButton")
            screen.shot("CV-DT2-empty", "treatmentFlow.listening.transcript")
            screen.tap("treatmentFlow.listening.finishButton")
            screen.shot("CV-DT3", "treatmentFlow.listening.heardNothing")
        }
        walkVisit(["-uiVoice", "scriptedFails"]) { screen in
            screen.tap("treatmentFlow.register.voiceButton")
            screen.shot("CV-DT2", "treatmentFlow.listening.transcript")
            screen.tap("treatmentFlow.listening.finishButton")
            screen.shot("CV-DT4", "treatmentFlow.organizing.progress", timeout: 2)
            screen.shot("CV-DT5", "treatmentFlow.failure")
        }
    }

    private func walkDictationReview() {
        walkVisit(["-uiVoice", "scripted"]) { screen in
            dictate(screen)
            screen.shot("CV-DT6a", "treatmentFlow.review")
            screen.tap("treatmentFlow.review.saveButton")
            screen.shot("CV-DT9", "treatmentFlow.form")
            dictate(screen)
            screen.shot("CV-DT6", "treatmentFlow.review")
            let rows = screen.app.buttons.matching(
                NSPredicate(format: "identifier BEGINSWITH 'treatmentFlow.review.card.'")
            )
            for index in 0..<rows.count where rows.element(boundBy: index).isSelected {
                screen.app.scrollAboveBottomBar(rows.element(boundBy: index))
                rows.element(boundBy: index).tap()
            }
            screen.shot("CV-DT7", bringing: "treatmentFlow.review.nothingChecked")
        }
        walkVisit(["-uiVoice", "scripted", "-UIPreferredContentSizeCategoryName",
                   "UICTContentSizeCategoryAccessibilityXXXL"]) { screen in
            dictate(screen)
            screen.shot("CV-DT8", "treatmentFlow.review")
        }
    }

    private func dictate(_ screen: PrototypeWalk) {
        screen.tap("treatmentFlow.register.voiceButton")
        screen.tap("treatmentFlow.listening.finishButton")
        _ = screen.waits("treatmentFlow.review", timeout: 20)
    }

    private func walkWhatToRecord() {
        walk(Self.more + ["-uiRecordSetup", "full"]) { screen in
            screen.settings("more.recordFieldsRow")
            screen.shot("MR-C2", "recordTemplate.tabs")
            screen.tap("recordTemplate.field.allergy")
            screen.shot("MR-C5", "fieldEditor.preview")
        }
        walk(Self.more + ["-uiRecordSetup", "full"]) { screen in
            screen.settings("more.recordFieldsRow")
            screen.tap("recordTemplate.field.\(Self.skinLineKey)")
            screen.shot("MR-C4", "fieldEditor.preview")
        }
        walk(Self.more + ["-uiRecordSetup", "full"]) { screen in
            screen.settings("more.recordFieldsRow")
            guard screen.segment("recordTemplate.tabs", 1) else { return }
            screen.shot("MR-C3", prefix: "recordTemplate.field.")
            screen.tap("recordTemplate.field.reaction")
            screen.shot("MR-C8", "fieldEditor.preview")
        }
        walk(Self.more + ["-uiRecordSetup", "full"]) { screen in
            screen.settings("more.recordFieldsRow")
            screen.tap(prefix: "recordTemplate.field.esthetician.products")
            screen.shot("MR-S1", bringing: "products.row.B2000000-0000-4000-8000-0000000000A2")
        }
        walk(Self.more + ["-uiRecordSetup", "thingOff"]) { screen in
            screen.settings("more.recordFieldsRow")
            guard screen.segment("recordTemplate.tabs", 1) else { return }
            screen.shot("MR-C3-off", bringing: "recordTemplate.field.aftercare")
        }
    }

    private func walkClientForms() {
        walk(Self.more + ["-uiRecordSetup", "full"]) { screen in
            guard screen.tab(1) else { return }
            screen.tap("clients.addButton")
            screen.shot("CV-CL3", "newClient.nameField")
            screen.shot("CV-CL3-lines", bringing: "newClient.fieldLines")
        }
        walkProfile(["-uiRecordSetup", "full"]) { screen in
            guard screen.segment("clientRecord.sections", 2) else { return }
            screen.shot("MR-O10", bringing: "clientRecord.editWhatToRecord")
            screen.tap("clientRecord.editWhatToRecord")
            screen.shot("MR-O10-sheet", "recordTemplate.tabs")
        }
    }

    private static let skinLineKey = "custom-B2000000-0000-4000-8000-000000000002"
}
