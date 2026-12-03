//
//  ClientFlowsTourUITests+TreatmentSaved.swift
//  BelloHubUITests
//

import XCTest

/// Area a, continued: the saved step and its follow-up cards, a reaction, the voice path, and the flows the client
/// record opens (reuse a visit, resume a draft, fill a pending booking).
extension ClientFlowsTourUITests {
    func walkTreatmentSaved() {
        let app = launchFlow()
        guard wait(app, "treatmentFlow.form", timeout: 30) else { return }
        app.typeNotes("Pele um pouco sensível nas bochechas.")
        app.openVisitRow("return")
        tap(app, "treatmentFlow.next.weeks.6")
        tap(app, "treatmentFlow.form.saveButton", scroll: false)
        guard wait(app, "treatmentFlow.saved", timeout: 15) else {
            app.terminate()
            return
        }
        shot(app, "saved")
        scrollShots(app, "saved", pages: 2)
        if tap(app, "treatmentFlow.saved.remindTomorrow", timeout: 2) { shot(app, "saved-remind-tomorrow") }
        if tap(app, "treatmentFlow.saved.sendAftercare", timeout: 2) {
            shot(app, "saved-send-aftercare")
            close(app)
        }
        if tap(app, "treatmentFlow.next.bookButton", timeout: 3) {
            shot(app, "saved-book-next")
            close(app, ["newAppointment.cancelButton"])
        }
        if tap(app, "treatmentFlow.saved.historyButton", timeout: 3), wait(app, "visitDetail.overview") {
            shot(app, "saved-open-record")
        }
        app.terminate()
    }

    func walkTreatmentReaction() {
        let app = launchFlow()
        guard wait(app, "treatmentFlow.form", timeout: 30) else { return }
        app.typeNotes("Vermelhidão na bochecha esquerda.")
        app.openVisitRow("result")
        if tap(app, "treatmentFlow.form.result.reaction") { shot(app, "form-result-reaction") }
        tap(app, "treatmentFlow.form.saveButton", scroll: false)
        if wait(app, "treatmentFlow.saved.reactionNotice", timeout: 15) {
            shot(app, "saved-reaction")
            app.swipeUp()
            shot(app, "saved-reaction-lower")
            if tap(app, "treatmentFlow.saved.logReaction"), wait(app, "incident.form") {
                shot(app, "saved-log-reaction")
            }
        }
        app.terminate()
    }

    func walkTreatmentVoice() {
        let app = launchFlow(voice: true)
        guard wait(app, "treatmentFlow.register.voiceButton", timeout: 30) else { return }
        shot(app, "voice-form")
        tap(app, "treatmentFlow.register.voiceButton", scroll: false)
        if wait(app, "treatmentFlow.listening") { shot(app, "voice-listening") }
        tap(app, "treatmentFlow.listening.finishButton", scroll: false)
        if app.element("treatmentFlow.organizing").waitToExist(timeout: 3) { shot(app, "voice-organizing") }
        guard wait(app, "treatmentFlow.review", timeout: 20) else {
            app.terminate()
            return
        }
        shot(app, "voice-review")
        scrollShots(app, "voice-review", pages: 2)
        let card = app.buttons.matching(NSPredicate(format: "identifier ENDSWITH '.edit'")).firstMatch
        if card.waitToExist(timeout: 3) {
            app.scrollAboveBottomBar(card)
            card.tap()
            shot(app, "voice-review-edit-card")
            app.dismissKeyboard()
            let cancel = app.buttons.matching(NSPredicate(format: "identifier ENDSWITH '.cancelEdit'")).firstMatch
            if cancel.exists { cancel.tap() }
        }
        let keepAll = app.buttons["treatmentFlow.review.keepAllButton"]
        if keepAll.waitToExist(timeout: 5) {
            app.scrollAboveBottomBar(keepAll)
            keepAll.tap()
            shot(app, "voice-review-all-kept")
        }
        tap(app, "treatmentFlow.review.saveButton", scroll: false)
        if wait(app, "treatmentFlow.form", timeout: 15) { shot(app, "voice-back-in-form") }
        app.terminate()
    }

    func walkTreatmentFromRecord() {
        let reuse = launchProfile()
        if openVisit(reuse, Self.ana), tap(reuse, "visitDetail.reuseButton") {
            _ = reuse.element("reuseVisit.start").waitToExist(timeout: 8)
            shot(reuse, "reuse-previous-sheet")
            if tap(reuse, "reuseVisit.start"), reuse.element("treatmentFlow.form").waitToExist(timeout: 15) {
                shot(reuse, "form-reused")
            }
        }
        reuse.terminate()

        let draft = launchProfile()
        if openVisit(draft, Self.draftRecord) {
            shot(draft, "draft-visit-detail")
            if tap(draft, "visitDetail.continueButton"), draft.element("treatmentFlow.form").waitToExist(timeout: 15) {
                shot(draft, "draft-resumed")
            }
        }
        draft.terminate()

        let pending = launchProfile()
        let fill = pending.buttons["clientRecord.pending.fill.\(Self.pendingAppointment)"]
        if pending.scrollUntilExists(fill) {
            pending.scrollAboveBottomBar(fill)
            shot(pending, "record-pending-booking")
            fill.tap()
            if pending.element("treatmentFlow.form").waitToExist(timeout: 15) {
                shot(pending, "form-for-booking")
                pending.typeNotes("Pele calma.")
                tap(pending, "treatmentFlow.form.saveButton", scroll: false)
                if wait(pending, "treatmentFlow.saved", timeout: 15) {
                    shot(pending, "saved-booking")
                    scrollShots(pending, "saved-booking", pages: 1)
                }
            }
        } else {
            miss("pending booking row")
        }
        pending.terminate()
    }

    /// Opens a visit of Ana's history by its record id.
    func openVisit(_ app: XCUIApplication, _ id: String) -> Bool {
        let card = app.element("clientRecord.visit.\(id)")
        guard app.scrollUntilExists(card) else {
            miss("visit card \(id)")
            return false
        }
        app.scrollAboveBottomBar(card)
        card.tap()
        return wait(app, "visitDetail.overview")
    }
}
