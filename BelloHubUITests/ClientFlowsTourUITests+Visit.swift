//
//  ClientFlowsTourUITests+Visit.swift
//  BelloHubUITests
//

import XCTest

/// Area b: the visit details (Screens/Records/Visit), their sheets, and the record history with its corrections.
extension ClientFlowsTourUITests {
    func walkVisitDetail() {
        let light = launchProfile(light: true)
        if openVisit(light, Self.ana) { shot(light, "detail-locked", light: true) }
        light.terminate()

        let app = launchProfile()
        guard openVisit(app, Self.ana) else { return }
        shot(app, "detail-locked")
        scrollShots(app, "detail-locked", pages: 3)
        if tap(app, "visitDetail.history", timeout: 3) { shot(app, "detail-change-history") }
        app.terminate()
        walkVisitWithPhoto()
    }

    /// A visit saved just now with a photo: the photos card, the viewer and the comparison.
    func walkVisitWithPhoto() {
        let flow = launchFlow()
        guard wait(flow, "treatmentFlow.form", timeout: 30) else { return }
        tap(flow, "treatmentFlow.photos.takeButton")
        if wait(flow, "treatmentFlow.camera.captureButton", timeout: 15) {
            tap(flow, "treatmentFlow.camera.captureButton", scroll: false)
            tap(flow, "treatmentFlow.camera.saveButton", scroll: false)
        }
        _ = flow.element(withPrefix: "treatmentFlow.photos.row.").waitToExist(timeout: 20)
        flow.typeNotes("Pele calma.")
        tap(flow, "treatmentFlow.form.saveButton", scroll: false)
        guard wait(flow, "treatmentFlow.saved", timeout: 15), tap(flow, "treatmentFlow.saved.historyButton"),
              wait(flow, "visitDetail.overview") else {
            flow.terminate()
            return
        }
        shot(flow, "detail-open")
        scrollShots(flow, "detail-open", pages: 2)
        let photo = flow.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'visitDetail.photo.'")).firstMatch
        if photo.waitToExist(timeout: 5) {
            flow.scrollUntilHittable(photo)
            photo.tap()
            if wait(flow, "photoViewer.pages") { shot(flow, "photo-viewer") }
            close(flow, ["photoViewer.closeButton"])
        }
        if tap(flow, "visitDetail.comparePhotos", timeout: 3) {
            shot(flow, "photo-compare")
            close(flow)
        }
        if tap(flow, "visitDetail.addPhoto", timeout: 3) {
            shot(flow, "add-photo")
            close(flow)
        }
        if tap(flow, "visitDetail.completeButton", timeout: 3) {
            shot(flow, "detail-open-edit")
            close(flow, ["treatmentFlow.register.cancelButton"])
        }
        flow.terminate()
    }

    func walkVisitSheets() {
        let app = launchProfile()
        guard openVisit(app, Self.ana) else { return }
        if tap(app, "visitDetail.menu", scroll: false) {
            shot(app, "detail-menu")
            if tap(app, "visitDetail.menu.linkBooking", timeout: 2, scroll: false) {
                shot(app, "detail-link-booking")
            }
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
        }
        let day = ["visitDetail.setDayInline", "visitDetail.day"].first { app.buttons[$0].exists }
        if let day, tap(app, day) {
            shot(app, "visit-day-sheet")
            close(app, ["visitDay.cancel"])
        } else {
            miss("visit day sheet")
        }
        if tap(app, "visitDetail.plan", timeout: 2) {
            shot(app, "detail-plan-row")
            close(app)
        }
        if tap(app, "visitDetail.reportIncident", timeout: 3) {
            shot(app, "detail-report-incident")
            close(app, ["incident.cancelButton"])
        }
        if tap(app, "visitDetail.completeButton", timeout: 3), wait(app, "recordHistory.correction.form") {
            shot(app, "correction-after-24h")
            app.swipeUp()
            shot(app, "correction-after-24h-lower")
            close(app, ["recordHistory.correction.cancelButton"])
        }
        app.terminate()
    }

    func walkRecordHistory() {
        let app = launch(["-uiSeed", "clientWithHealth", "-uiRecords", "-uiRoute", "recordHistory"])
        guard wait(app, "recordHistory.overview", timeout: 30) else { return }
        shot(app, "record-history")
        scrollShots(app, "record-history", pages: 2)
        app.tapRow("recordHistory.change.\(Self.ana)", expecting: "recordHistory.correction.form")
        shot(app, "history-correction")
        tap(app, "recordHistory.correction.saveButton", scroll: false)
        if app.element("recordHistory.correction.problem").waitToExist(timeout: 5) {
            shot(app, "history-correction-no-reason")
        }
        close(app, ["recordHistory.correction.cancelButton"])
        let incident = app.element(withPrefix: "recordHistory.incident.")
        if incident.waitToExist(timeout: 3) {
            app.scrollUntilHittable(incident)
            incident.tap()
            if wait(app, "incidentDetail.form") { shot(app, "incident-detail") }
        }
        app.terminate()
    }
}
