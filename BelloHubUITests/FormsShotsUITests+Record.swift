//
//  FormsShotsUITests+Record.swift
//  BelloHubUITests
//

import XCTest

/// The record path of the capture pass: Documents empty and full (A23a, A29c), Add (F7) and every door of it (F8a,
/// A21b, A22a, A22b), the Kept filter (A23b-filtro), each kept document (A23c to A23f, F17) and the links that wait
/// (A23a with Waiting, from the boards' Marina).
extension FormsShotsUITests {
    /// A door of Add (or a kept row): the picture's id, what to tap, what proves the screen.
    struct Door {
        let id: String
        let choice: String
        let ready: [String]

        init(_ id: String, _ choice: String, _ ready: [String]) {
            self.id = id
            self.choice = choice
            self.ready = ready
        }
    }

    /// The owner's question: a client with no document yet, Documents, Add.
    func walkDocumentsEmpty() {
        walkRecord([]) { screen in
            screen.shot(code("A23a-empty"), "clientRecord.documents")
            guard addDocument(nil, screen) else { return }
            screen.shot(code("F7-empty"), addItem("clientRecord.documents.sendForm", screen), named: "sendForm")
        }
    }

    /// Every door of Add, each from a fresh launch so no sheet is left over the next one.
    func walkDocumentsDoors() {
        let seeds = ["-uiClientMode", "-uiConsentByLink", "-uiCamera", "scripted"]
        walkRecord(seeds) { screen in
            screen.shot(code("A23a-signedByLink"), "clientRecord.documents")
            guard addDocument(nil, screen) else { return }
            screen.shot(code("F7"), addItem("clientRecord.documents.sendForm", screen), named: "sendForm")
        }
        let chooser = ["clientMode.choose.list", "clientMode.choose.empty"]
        let doors = [
            Door("F8a", "clientRecord.documents.sendForm", ["formSend.batch", "formSend.choose"]),
            Door("F8a-signature", "clientRecord.documents.askSignature", ["formSend.choose", "formSend.batch"]),
            Door("F7-fillForm", "clientRecord.documents.fillForm", chooser),
            Door("F7-signConsent", "clientRecord.documents.signConsent", chooser),
            Door("A21b", "clientRecord.documents.addConsent", ["consent.saveButton"]),
            Door("A22a", "clientRecord.documents.addFile", ["clientFile.saveButton"]),
            Door("A22b", "clientRecord.documents.recordPatchTest", ["patch.saveButton"])
        ]
        for door in doors {
            walkRecord(seeds) { screen in
                guard addDocument(door.choice, screen) else { return }
                shot(door.id, any: door.ready, screen, timeout: 15)
                if door.id == "F8a" { otherChoices(screen) }
            }
        }
    }

    /// F8a (D250): "Other" opens the whole list of what can be sent.
    private func otherChoices(_ screen: PrototypeWalk) {
        let other = screen.app.buttons["formSend.batch.other"]
        guard other.waitToExist(timeout: 3) else { return screen.miss("F8a: no Other") }
        screen.tap(other, named: "formSend.batch.other")
        shot("F8a-other", any: ["formSend.batch", "formSend.choose"], screen)
    }

    /// Kept with six documents of three kinds: the filter shows (A23a, A23b-filtro).
    func walkDocumentsKept() {
        walkRecord(["-uiDocuments"]) { screen in
            screen.shot(code("A23a"), "clientRecord.documents")
            let filter = screen.app.buttons["clientRecord.documents.filter"].firstMatch
            guard screen.app.scrollUntilExists(filter) else { return screen.miss("A23b-filtro: no filter") }
            screen.app.scrollAboveBottomBar(filter)
            screen.tap(filter, named: "clientRecord.documents.filter")
            // The filter is a native menu: its items read by their words.
            let item = screen.app.descendants(matching: .any).matching(NSPredicate(
                format: "elementType == %d OR identifier BEGINSWITH %@",
                XCUIElement.ElementType.menuItem.rawValue, "clientRecord.documents.filter."
            )).firstMatch
            screen.shot(code("A23b-filtro"), item, named: "filter menu")
        }
    }

    /// Each kind of kept document, opened (A23c/F17 the signed copy, A23d the signed paper, A23e a file, A23f a
    /// patch test).
    func walkDocumentsDetails() {
        walkRecord(["-uiConsentByLink"]) { screen in
            screen.tap("clientRecord.documents.consent.\(Self.signedByLinkID)")
            screen.shot(code("A23c"), "consentCopy.pdf", timeout: 15)
            screen.shot(code("F17"), "consentCopy.share")
        }
        let rows = [
            Door("A23d", "clientRecord.documents.consent.", ["documentDetail.close", "consent.saveButton"]),
            Door("A23e", "clientRecord.documents.file.", ["documentDetail.close", "clientFile.nameField"]),
            Door("A23f", "clientRecord.documents.patchTest.", ["documentDetail.close", "patch.resultPicker"])
        ]
        for row in rows {
            walkRecord(["-uiDocuments"]) { screen in
                guard screen.tap(prefix: row.choice) else { return }
                shot(row.id, any: row.ready, screen, timeout: 15)
            }
        }
    }

    /// The boards' Marina has links that wait, one opened and one expired (A23a's Waiting part).
    func walkDocumentsWaiting() {
        let day = ["-uiSeed", "onboarded", "-uiHome", "-uiPlan", "active", "-uiFormBoards", "-uiInbox", "fixtures"]
        walk(day) { screen in
            guard screen.tab(1) else { return }
            let row = screen.app.clientRows.matching(NSPredicate(format: "label CONTAINS %@", "Marina")).firstMatch
            guard row.waitToExist(timeout: 15) || screen.app.scrollUntilExists(row) else {
                return screen.miss("no Marina")
            }
            screen.app.scrollAboveBottomBar(row)
            guard screen.tap(row, named: "Marina"), screen.waits("clientProfile.name"), openDocuments(screen) else {
                return
            }
            screen.shot(code("A23a-waiting"), "clientRecord.documents")
            screen.tap(prefix: "clientRecord.documents.link.")
            shot("A23a-link", any: ["formLink.status"], screen)
        }
    }
}
