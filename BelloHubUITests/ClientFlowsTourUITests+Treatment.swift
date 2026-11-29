//
//  ClientFlowsTourUITests+Treatment.swift
//  BelloHubUITests
//

import XCTest

/// Area a: Registrar atendimento (Screens/Treatment), from each entry point to the saved step.
extension ClientFlowsTourUITests {
    func walkTreatmentEntryPoints() {
        let light = launchProfile(light: true)
        shot(light, "record-register-entry", light: true)
        light.terminate()

        let record = launchProfile()
        shot(record, "record-register-entry")
        if tap(record, "clientRecord.registerButton") {
            _ = record.element("treatmentFlow.form").waitToExist(timeout: 15)
            shot(record, "form-from-record")
        }
        record.terminate()

        let home = launch(["-uiSeed", "onboarded", "-uiHome"])
        _ = home.staticTexts["home.greeting"].waitToExist(timeout: 15)
        shot(home, "home-quick-actions")
        if tap(home, "home.quick.registerVisit", scroll: false), wait(home, "clientPicker.list") {
            shot(home, "home-client-picker")
            let first = home.descendants(matching: .any)["clientPicker.list"].buttons.firstMatch
            if first.waitToExist(timeout: 5) {
                first.tap()
                _ = home.element("treatmentFlow.form").waitToExist(timeout: 15)
                shot(home, "form-from-home")
            } else {
                miss("client picker row")
            }
        }
        home.terminate()
        walkTreatmentAgendaEntries()
    }

    func walkTreatmentAgendaEntries() {
        for (index, row) in ["debugAppointments.upcoming", "debugAppointments.missed"].enumerated() {
            let app = launch(["-uiSeed", "appointments", "-uiRoute", "appointments"])
            guard tap(app, row, timeout: 15) else {
                app.terminate()
                continue
            }
            _ = app.element("appointment.detail").waitToExist(timeout: 10)
            shot(app, "agenda-appointment-\(index + 1)")
            app.swipeUp()
            shot(app, "agenda-appointment-\(index + 1)-actions")
            let register = ["appointment.registerVisitButton", "appointment.registerNowButton"]
                .map { app.buttons[$0].firstMatch }.first { $0.exists }
            if let register {
                app.scrollAboveBottomBar(register)
                register.tap()
                _ = app.element("treatmentFlow.form").waitToExist(timeout: 15)
                shot(app, "form-from-agenda")
            } else {
                miss("no Register on \(row)")
            }
            app.terminate()
        }
        let home = launch(["-uiSeed", "onboarded", "-uiHome"])
        _ = home.staticTexts["home.greeting"].waitToExist(timeout: 15)
        if tap(home, "home.next.beforeYouStart"), wait(home, "beforeYouStart.overview") {
            shot(home, "before-you-start")
            home.swipeUp()
            shot(home, "before-you-start-lower")
            if tap(home, "beforeYouStart.startButton") {
                _ = home.element("treatmentFlow.form").waitToExist(timeout: 15)
                shot(home, "form-from-before-you-start")
            }
        }
        home.terminate()
    }

    func walkTreatmentForm() {
        let light = launchFlow(light: true)
        _ = light.element("treatmentFlow.form").waitToExist(timeout: 30)
        shot(light, "form-top", light: true)
        light.terminate()

        let app = launchFlow()
        guard wait(app, "treatmentFlow.form", timeout: 30) else { return }
        shot(app, "form-top")
        scrollShots(app, "form", pages: 3)
        for _ in 0..<5 { app.swipeDown() }
        tap(app, "treatmentFlow.form.saveButton", scroll: false)
        if app.element("treatmentFlow.form.emptyError").waitToExist(timeout: 5) {
            shot(app, "form-empty-error")
        } else {
            miss("empty error")
        }
        walkTreatmentOptions(app)
        walkTreatmentFormControls(app)
        app.terminate()
    }

    func walkTreatmentOptions(_ app: XCUIApplication) {
        let add = app.buttons.matching(NSPredicate(format: "identifier ENDSWITH '.addOption'")).firstMatch
        if add.waitToExist(timeout: 5) {
            app.scrollAboveBottomBar(add)
            _ = tapSafely(app, add, "addOption")
            shot(app, "add-option-sheet")
            softType(app, "optionAdd.field", "Tipo VII")
            shot(app, "add-option-typed-new")
            close(app, ["optionAdd.cancel"])
        } else {
            miss("add option chip")
        }
        let option = app.buttons.matching(NSPredicate(format: "identifier CONTAINS '.option.'")).firstMatch
        if option.waitToExist(timeout: 5) {
            app.scrollAboveBottomBar(option)
            _ = tapSafely(app, option, "option chip")
            shot(app, "option-selected")
            option.press(forDuration: 1.2)
            shot(app, "option-long-press")
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
        } else {
            miss("option chip")
        }
        for _ in 0..<5 { app.swipeDown() }
        if tap(app, "visitForm.servicePicker") {
            shot(app, "service-list")
            if tap(app, "visitForm.service.1", timeout: 3, scroll: false) {
                _ = app.element("treatmentFlow.form").waitToExist(timeout: 5)
                shot(app, "service-changed")
            } else {
                app.goBack()
            }
        }
        let options = app.buttons.matching(NSPredicate(format: "identifier ENDSWITH '.options'")).firstMatch
        if options.waitToExist(timeout: 3), tapSafely(app, options, "options row") {
            shot(app, "option-list")
            app.goBack()
        }
    }

    func walkTreatmentFormControls(_ app: XCUIApplication) {
        if tap(app, "treatmentFlow.form.sameAsLastButton", timeout: 3) { shot(app, "same-as-last") }
        if tap(app, "treatmentFlow.form.moreFields", timeout: 3) { shot(app, "more-fields") }
        if tap(app, "treatmentFlow.next.weeks.6", timeout: 5) { shot(app, "next-session-6-weeks") }
        if tap(app, "treatmentFlow.next.date", timeout: 3) {
            shot(app, "next-session-date")
            close(app)
        }
        if tap(app, "visitForm.plan", timeout: 3) {
            shot(app, "plan-card")
            close(app)
        }
        if tap(app, "visitForm.date", timeout: 3) {
            shot(app, "visit-date")
            close(app)
        }
        app.swipeDown()
        if tap(app, "treatmentFlow.register.cancelButton", scroll: false) {
            shot(app, "close-dialog")
            tap(app, "treatmentFlow.stayButton", timeout: 3, scroll: false)
        }
    }

    func walkTreatmentPhotos() {
        let app = launchFlow()
        guard wait(app, "treatmentFlow.form", timeout: 30) else { return }
        guard tap(app, "treatmentFlow.photos.takeButton"), wait(app, "treatmentFlow.camera.captureButton") else {
            app.terminate()
            return
        }
        shot(app, "camera")
        if tap(app, "treatmentFlow.camera.referenceToggle", timeout: 2, scroll: false) { shot(app, "camera-reference") }
        if tap(app, "treatmentFlow.camera.flashToggle", timeout: 2, scroll: false) { shot(app, "camera-flash") }
        tap(app, "treatmentFlow.camera.captureButton", scroll: false)
        if wait(app, "treatmentFlow.camera.reviewScreen") { shot(app, "camera-review") }
        if tap(app, "treatmentFlow.camera.visibilityPicker", timeout: 2, scroll: false) {
            shot(app, "camera-visibility")
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap()
        }
        tap(app, "treatmentFlow.camera.saveButton", scroll: false)
        let tile = app.element(withPrefix: "treatmentFlow.photos.row.")
        if tile.waitToExist(timeout: 20) {
            app.scrollAboveBottomBar(tile)
            shot(app, "form-with-photo")
            tile.tap()
            shot(app, "photo-tile-actions")
            close(app)
        }
        if tap(app, "treatmentFlow.photos.libraryButton", timeout: 3) {
            shot(app, "photo-library")
            close(app)
        }
        app.terminate()
    }
}
