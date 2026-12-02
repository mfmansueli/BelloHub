//
//  PrototypeShotsUITests+Record.swift
//  BelloHubUITests
//

import XCTest

/// FC: the client record, its sections, its menu, a visit's details, corrections, and health and consents.
extension PrototypeShotsUITests {
    private static let openPhoto = "clientRecord.photos.photo.C0FFEE00-0000-4000-8000-00000000B004"
    private static let sessionsPost = "clientRecord.photos.createPost.sessions.C0FFEE00-0000-4000-8000-00000000B104"
    private static let draftRecord = "C0FFEE00-0000-4000-8000-00000000A003"

    func walkRecord() {
        walkProfile(["-uiRecordPhotos"]) { screen in
            screen.shot("FC-01", "clientProfile.name")
            screen.peek("FC-40", "clientProfile.photoMenu")
            screen.strayed()
            screen.scrolled("FC-02")
            screen.swipeDown()
            for (filter, code) in [("visits", "FC-41"), ("answers", "FC-42"), ("checkins", "FC-43")] {
                screen.tap("clientRecord.timeline.filter.\(filter)")
                screen.shot(code, "clientRecord.timeline.filter.\(filter)")
            }
            screen.tap("clientRecord.timeline.filter.all")
            showSection(screen, 2)
            screen.shot("FC-03", "clientRecord.info")
            screen.parts("FC-04", "FC-59")
            screen.tap("clientProfile.knowledgeEditButton")
            screen.shot("FC-05", "clientKnowledge.lists")
            screen.tap("clientKnowledge.newOption.allergies")
            screen.shot("FC-07", "optionAdd.field")
        }
        walkProfile(["-uiRecordPhotos"]) { screen in
            showSection(screen, 3)
            screen.shot("FC-14", "clientRecord.documents")
            screen.scrolled("FC-15")
        }
    }

    func walkRecordPhotos() {
        walkProfile(["-uiRecordPhotos"]) { screen in
            showSection(screen, 1)
            screen.shot("FC-08", "clientRecord.photos.filter.all")
            screen.shot("FC-09", bringing: "clientRecord.photos.createPost.\(XCUIApplication.lockedRecordID)")
            screen.shot("FC-10", bringing: Self.sessionsPost)
            for (filter, code) in [("before", "FC-44"), ("after", "FC-45"), ("progress", "FC-46")] {
                screen.tap("clientRecord.photos.filter.\(filter)")
                screen.shot(code, "clientRecord.photos.filter.\(filter)")
            }
        }
        walkProfile(["-uiRecordPhotos"]) { screen in
            showSection(screen, 1)
            let tile = screen.app.buttons[Self.openPhoto]
            guard screen.app.scrollUntilExists(tile, limit: 8) else { return screen.miss("FC-11: no open photo") }
            screen.app.bringIntoView(tile)
            guard screen.hold(tile, named: "the photo of FC-11") else { return }
            screen.peeked("FC-11")
            _ = tile.waitToBeHittable(timeout: 5)
            screen.tap(tile, named: "photo")
            screen.shot("FC-12", "photoViewer.pages")
            screen.peek("FC-48", "photoViewer.kind")
            screen.peek("FC-49", "photoViewer.visibility")
        }
        walkProfile(["-uiRecordPhotos"]) { screen in
            showSection(screen, 1)
            screen.tap("clientRecord.photos.compare")
            screen.shot("FC-47", "clientRecord.photos.compareCancel")
            let before = "clientRecord.photos.photo.C0FFEE00-0000-4000-8000-00000000B001"
            let after = "clientRecord.photos.photo.C0FFEE00-0000-4000-8000-00000000B002"
            screen.tap(before)
            screen.tap(after)
            screen.shot("FC-13", "photoCompare.done")
            screen.segment("photoCompare.mode", 1)
            screen.shot("FC-50", "photoCompare.done")
            screen.strayed()
            let slider = screen.app.sliders["recordHistory.compare.slider"]
            guard slider.waitToExist(timeout: 4) else { return screen.miss("FC-68: no slider") }
            slider.adjust(toNormalizedSliderPosition: 0)
            screen.shot("FC-68", "photoCompare.done")
            screen.strayed()
            slider.adjust(toNormalizedSliderPosition: 1)
            screen.shot("FC-69", "photoCompare.done")
        }
    }

    func walkRecordMenu() {
        walkProfile { screen in
            screen.tap("clientRecord.menu")
            screen.shot("FC-16", "clientRecord.menu.edit")
        }
        walkProfile { screen in
            chooseMenu(screen, "clientRecord.menu.incident")
            screen.shot("FC-26", "incident.form")
            screen.scrolled("FC-60")
            screen.tap("incident.visitPicker")
            screen.shot("FC-52", screen.app.navigationBars.element(boundBy: 0), named: "visits")
            screen.back()
            screen.waits("incident.form")
            screen.swipeDown()
            screen.tap("incident.symptom.swelling")
            screen.segment("incident.severityPicker", 1)
            screen.tap("incident.saveButton")
            screen.shot("FC-27", "incident.saved")
            screen.tap("incident.doneButton")
            screen.waits("clientProfile.name")
            screen.tap(prefix: "recordHistory.incident.")
            screen.shot("FC-28", "incidentDetail.form")
            screen.tap("incidentDetail.editButton")
            screen.shot("FC-53", screen.app.navigationBars.firstMatch, named: "the reaction's form")
        }
        walkProfile { screen in
            chooseMenu(screen, "clientRecord.menu.export")
            screen.shot("FC-29", "exportRecord.form")
            screen.scrolled("FC-61")
            screen.swipeDown()
            screen.segment("exportRecord.audience", 1)
            screen.shot("FC-30", "exportRecord.notesToggle")
            screen.tap("exportRecord.exportButton")
            screen.shot("FC-31", "exportRecord.ready", timeout: 20)
        }
        walkProfile { screen in
            chooseMenu(screen, "clientRecord.menu.newPlan")
            screen.shot("FC-32", "sessionPlan.timeline")
            screen.scrolled("FC-62")
            screen.swipeDown()
            screen.tap("sessionPlan.servicePicker")
            screen.shot("FC-54", screen.app.navigationBars.firstMatch, named: "services")
            screen.back()
            screen.type("Hidratação", "sessionPlan.nameField")
            screen.tap("sessionPlan.saveButton")
            screen.shot("FC-33", "sessionPlan.bookButton")
            screen.peek("FC-55", "sessionPlan.menu")
            screen.strayed()
            screen.scrolled("FC-63")
        }
    }

    func walkVisitDetail() {
        walkProfile(["-uiRecordPhotos"]) { screen in
            openVisit(screen, XCUIApplication.lockedRecordID)
            screen.shot("FC-17", "visitDetail.overview")
            screen.parts("FC-18", "FC-64")
            screen.swipeDown(3)
            screen.peek("FC-19", "visitDetail.menu")
            screen.strayed()
            screen.tap("visitDetail.setDayInline")
            screen.shot("FC-51", screen.app.datePickers.firstMatch, named: "the day")
        }
        walkProfile { screen in
            openVisit(screen, XCUIApplication.lockedRecordID)
            screen.tap("visitDetail.reuseButton")
            screen.shot("FC-20", "reuseVisit.start")
        }
        walkProfile { screen in
            openVisit(screen, Self.draftRecord)
            screen.shot("FC-21", "visitDetail.continueButton")
        }
        walkProfile { screen in
            screen.shot("FC-22", bringing: "clientRecord.pending.fill.C0FFEE00-0000-4000-8000-00000000A004")
        }
    }

    func walkCorrection() {
        let route = ["-uiSeed", "clientWithHealth", "-uiRecords", "-uiRoute", "recordHistory"]
        walk(route) { screen in
            screen.shot("FC-23", "recordHistory.overview", timeout: 30)
            screen.tap("recordHistory.change.\(XCUIApplication.lockedRecordID)")
            screen.shot("FC-24", "recordHistory.correction.form")
            screen.type(" Sem ardência.", "recordHistory.correction.newValueField")
            screen.app.dismissKeyboard()
            screen.tap(screen.app.buttons["Esqueci de anotar"].firstMatch, named: "a reason")
            screen.shot("FC-25", "recordHistory.correction.form")
        }
    }

    func walkHealth() {
        let route = ["-uiSeed", "clientWithHealth", "-uiRoute", "health"]
        walk(route) { screen in
            screen.shot("FC-34", "health.recordPatchTestButton", timeout: 20)
            screen.tap("health.recordPatchTestButton")
            screen.shot("FC-35", "patch.saveButton")
            screen.scrolled("FC-65")
        }
        walk(route) { screen in
            screen.tap("health.addFormButton", timeout: 20)
            screen.shot("FC-56", screen.app.buttons.firstMatch, named: "the paper's form")
        }
        walk(route + ["-uiCamera", "scripted"]) { screen in
            screen.tap("health.addConsentButton", timeout: 20)
            screen.shot("FC-36", "consent.saveButton")
            screen.peek("FC-57", "consent.kindPicker")
            screen.strayed()
            screen.scrolled("FC-66")
            screen.tap("consent.scanButton")
            screen.shot("FC-37", "consent.documentPreview", timeout: 20)
            screen.tap("consent.closeButton")
            screen.shot("FC-38", "consent.discardConfirmButton")
        }
        walk(route + ["-uiCamera", "scripted"]) { screen in
            screen.tap("health.addConsentButton", timeout: 20)
            screen.tap("consent.scanButton")
            screen.waits("consent.documentPreview", timeout: 20)
            screen.tap("consent.saveButton")
            _ = screen.app.buttons["consent.saveButton"].waitToVanish(timeout: 8)
            screen.shot("FC-58", "health.recordPatchTestButton")
        }
    }

    // MARK: - Steps

    /// The record's sections: Histórico, Fotos, Informações, Documentos.
    private func showSection(_ screen: PrototypeWalk, _ index: Int) {
        screen.swipeDown()
        let sections = screen.app.element("clientRecord.sections")
        if screen.app.scrollUntilExists(sections, limit: 6) { screen.app.bringIntoView(sections) }
        screen.segment("clientRecord.sections", index)
    }

    private func chooseMenu(_ screen: PrototypeWalk, _ item: String) {
        guard screen.tap("clientRecord.menu") else { return }
        let entry = screen.app.buttons[item].firstMatch
        for _ in 0..<2 where !entry.waitToExist(timeout: 2) && screen.app.collectionViews.firstMatch.exists {
            screen.app.collectionViews.firstMatch.swipeUp()
        }
        guard entry.waitToBeHittable(timeout: 3) else { return screen.miss("no menu item \(item)") }
        screen.tap(entry, named: item)
    }

    private func openVisit(_ screen: PrototypeWalk, _ id: String) {
        screen.tap("clientRecord.visit.\(id)")
        screen.waits("visitDetail.overview")
    }
}
