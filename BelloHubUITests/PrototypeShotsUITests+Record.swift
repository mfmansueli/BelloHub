//
//  PrototypeShotsUITests+Record.swift
//  BelloHubUITests
//

import XCTest

/// FC: the client record, its sections, its menu, a visit's details, corrections, and health and consents.
extension PrototypeShotsUITests {
    private static let openPhoto = "clientRecord.photos.photo.C0FFEE00-0000-4000-8000-00000000B004"
    private static let draftRecord = "C0FFEE00-0000-4000-8000-00000000A003"

    func walkRecord() {
        walkProfile(["-uiRecordPhotos"]) { screen in
            screen.shot("FC-01", "clientProfile.name")
            screen.peek("FC-40", "clientProfile.photoMenu")
            screen.strayed()
            let filters = "clientRecord.timeline.filters"
            screen.peek("FC-96", filters)
            screen.strayed()
            for (option, index, code) in [("visits", 1, "FC-41"), ("answers", 2, "FC-42"), ("checkins", 3, "FC-43")] {
                screen.filter("clientRecord.timeline.filter.\(option)", at: index, in: filters)
                screen.shot(code, filters)
            }
            screen.filter("clientRecord.timeline.filter.all", at: 0, in: filters)
            showSection(screen, 2)
            screen.shot("FC-03", "clientRecord.info")
            screen.app.openKnowledgeLists()
            screen.shot("FC-05", "clientKnowledge.lists")
            screen.tap("clientKnowledge.newOption.allergies")
            screen.shot("FC-07", "optionAdd.field")
        }
        walkProfile(["-uiRecordPhotos"]) { screen in
            showSection(screen, 3)
            screen.shot("FC-14", "clientRecord.documents")
            screen.tap("clientRecord.documents.add")
            screen.shot("FC-95", paperItem("clientRecord.documents.addConsent", screen), named: "Papel assinado")
        }
    }

    func walkRecordPhotos() {
        walkProfile(["-uiRecordPhotos"]) { screen in
            showSection(screen, 1)
            screen.shot("FC-08", "clientRecord.photos.filters")
            let filters = "clientRecord.photos.filters"
            screen.peek("FC-97", filters)
            for (option, index, code) in [("before", 1, "FC-44"), ("after", 2, "FC-45"), ("progress", 3, "FC-46")] {
                screen.filter("clientRecord.photos.filter.\(option)", at: index, in: filters)
                screen.shot(code, filters)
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
            screen.tap("photoCompare.chooseOthers")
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
            screen.tap("incident.symptom.swelling")
            screen.tap("incident.severity.moderate")
            screen.strayed()
            screen.tap("incident.visitPicker")
            screen.shot("FC-52", "incident.visit.none")
            screen.back()
            screen.waits("incident.form")
            screen.tap("incident.saveButton")
            screen.shot("FC-27", "incident.saved")
            screen.tap("incident.doneButton")
            screen.waits("clientProfile.name")
            screen.tap(prefix: "recordHistory.incident.")
            screen.shot("FC-28", "incidentDetail.form")
            screen.tap("incidentDetail.editButton")
            screen.shot("FC-53", "incidentDetail.editForm")
        }
        walkProfile { screen in
            chooseMenu(screen, "clientRecord.menu.export")
            screen.shot("FC-29", "exportRecord.form")
            screen.tap("exportRecord.audience.healthProfessional")
            screen.shot("FC-30", "exportRecord.notesToggle")
            screen.tap("exportRecord.exportButton")
            screen.shot("FC-31", "exportRecord.ready", timeout: 20)
        }
        walkProfile { screen in
            chooseMenu(screen, "clientRecord.menu.newPlan")
            screen.shot("FC-32", "sessionPlan.timeline")
            screen.tap("sessionPlan.servicePicker")
            screen.shot("FC-54", screen.app.navigationBars.firstMatch, named: "services")
            screen.back()
            screen.type("Hidratação", "sessionPlan.nameField")
            screen.tap("sessionPlan.saveButton")
            screen.shot("FC-33", "sessionPlan.bookButton")
            screen.peek("FC-55", "sessionPlan.menu")
        }
    }

    func walkVisitDetail() {
        walkProfile(["-uiRecordPhotos"]) { screen in
            openVisit(screen, XCUIApplication.lockedRecordID)
            screen.shot("FC-17", "visitDetail.overview")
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
        // A draft's line says Continue and opens the visit form on it (CV-HI1, FD-38).
        walkProfile { screen in
            screen.shot("FC-21", bringing: "clientRecord.visit.continue.\(Self.draftRecord)")
            screen.tap("clientRecord.visit.\(Self.draftRecord)")
            screen.shot("FC-21b", "visitForm.line", timeout: 15)
        }
        walkProfile { screen in
            screen.shot("FC-22", bringing: "clientRecord.pending.fill.C0FFEE00-0000-4000-8000-00000000A004")
        }
    }

    func walkCorrection() {
        let route = ["-uiSeed", "clientWithHealth", "-uiRecords", "-uiRoute", "lockedVisit"]
        walk(route) { screen in
            screen.shot("FC-23", "visitDetail.overview", timeout: 30)
            screen.tap("visitDetail.completeButton")
            screen.shot("FC-24", "recordHistory.correction.form")
            screen.type(" Sem ardência.", "recordHistory.correction.newValueField")
            screen.app.dismissKeyboard()
            screen.tap(screen.app.buttons["Esqueci de anotar"].firstMatch, named: "a reason")
            screen.shot("FC-25", "recordHistory.correction.form")
        }
    }

    /// Her papers on Documents (D173: the "Health and consents" folder is gone) and the sheets its Add opens.
    func walkHealth() {
        let route = ["-uiSeed", "clientWithHealth", "-uiRoute", "health"]
        walk(route) { screen in
            screen.shot("FC-34", "clientRecord.documents", timeout: 20)
            screen.tap("clientRecord.documents.add")
            screen.tap(paperItem("clientRecord.documents.recordPatchTest", screen), named: "Teste de alergia")
            screen.shot("FC-35", "patch.saveButton")
        }
        walk(route) { screen in
            screen.tap("clientRecord.documents.add", timeout: 20)
            screen.tap(paperItem("clientRecord.documents.addConsent", screen), named: "Papel assinado")
            screen.shot("FC-56", screen.app.buttons.firstMatch, named: "the paper's form")
        }
        walk(route + ["-uiCamera", "scripted"]) { screen in
            screen.tap("clientRecord.documents.add", timeout: 20)
            screen.tap(paperItem("clientRecord.documents.addConsent", screen), named: "Papel assinado")
            screen.shot("FC-36", "consent.saveButton")
            screen.peek("FC-57", "consent.kindPicker")
            screen.strayed()
            screen.tap("consent.scanButton")
            screen.shot("FC-37", "consent.documentPreview", timeout: 20)
            screen.tap("consent.cancelButton")
            screen.shot("FC-38", "consent.discardButton")
        }
        walk(route + ["-uiCamera", "scripted"]) { screen in
            screen.tap("clientRecord.documents.add", timeout: 20)
            screen.tap(paperItem("clientRecord.documents.addConsent", screen), named: "Papel assinado")
            screen.tap("consent.scanButton")
            screen.waits("consent.documentPreview", timeout: 20)
            screen.tap("consent.saveButton")
            _ = screen.app.buttons["consent.saveButton"].waitToVanish(timeout: 8)
            screen.shot("FC-58", prefix: "clientRecord.documents.consent.")
        }
    }

    // MARK: - Steps

    /// The record's sections: Histórico, Fotos, Informações, Documentos.
    func showSection(_ screen: PrototypeWalk, _ index: Int) {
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

    /// One item of Documents' Add, a native menu that reads by its words (pt-BR here), waited for (D304).
    private func paperItem(_ identifier: String, _ screen: PrototypeWalk) -> XCUIElement {
        let words = ["clientRecord.documents.addConsent": "Papel assinado",
                     "clientRecord.documents.recordPatchTest": "Teste de alergia"]
        let item = screen.app.menuItem(identifier, englishLabel: words[identifier] ?? identifier)
        _ = item.waitToExist(timeout: 6)
        return item
    }
}
