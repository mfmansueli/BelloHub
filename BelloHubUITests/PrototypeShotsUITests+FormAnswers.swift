//
//  PrototypeShotsUITests+FormAnswers.swift
//  BelloHubUITests
//

import XCTest

/// FO, CL and FC: where a new answer shows, its review, and keeping it in a field of the record.
extension PrototypeShotsUITests {
    func walkFormNews() {
        walkForms { screen in
            // "To sort out" sits below the first screen of Home (the page card, the next visit, the day): asking
            // whether its link can be tapped there fails the test instead of answering no, so it is scrolled up first.
            let seeAll = screen.app.buttons["home.today.seeAll"].firstMatch
            guard seeAll.waitToExist(timeout: 10) else { return screen.miss("IN-33: no See all") }
            screen.app.bringIntoView(seeAll)
            screen.tap(seeAll, named: "home.today.seeAll")
            screen.shot("IN-33", "home.todayList")
        }
        walkForms { screen in
            screen.tab(1)
            screen.shot("CL-38", "clients.list")
            screen.filter("clients.filter.toReview", at: 1, in: "clients.filters")
            screen.shot("CL-39", "clients.list")
            let row = screen.app.clientRows.matching(NSPredicate(format: "label CONTAINS 'Marina Costa'")).firstMatch
            guard screen.tap(row, named: "Marina Costa") else { return }
            screen.shot("FO-17", "clientRecord.news")
        }
        walkForms(["-uiFormBoardsState", "several"]) { screen in
            guard openPerson("Marina Costa", screen) else { return }
            screen.tap("clientRecord.news")
            screen.shot("FC-70", bringing: "clientRecord.timeline.group.toSee")
        }
    }

    func walkFormReview() {
        walkFormPage { screen in
            guard openFormAnswer(screen) else { return }
            screen.shot("FO-18", "formReview.header")
            screen.tap("formReview.pointsRow")
            screen.shot("FO-20", "formReview.points")
            screen.strayed()
            screen.tap("formReview.points.close")
            _ = screen.app.element("formReview.points.close").waitToVanish(timeout: 5)
            screen.tap("formReview.compareRow")
            screen.shot("FO-19", "formReview.compare")
            screen.strayed()
            screen.tap("formReview.compare.close")
            _ = screen.app.element("formReview.compare.close").waitToVanish(timeout: 5)
            let remember = screen.app.buttons["formReview.remember"].firstMatch
            guard screen.app.scrollUntilExists(remember, limit: 12) else { return screen.miss("FO-21: no remember") }
            screen.app.bringIntoView(remember, clearOf: screen.app.buttons["formReview.finish"])
            screen.strayed()
            screen.shot("FO-21", remember, named: "formReview.remember")
            // Opening the answer already reviewed it (D231): there is no Finish to tap, FO-30 is the page as it stays.
            screen.waits("formReview.header")
            screen.app.scrollToTop(limit: 3)
            screen.shot("FO-30", "formReview.header")
        }
    }

    func walkFormReviewFilter() {
        walkFormPage { screen in
            guard openFormAnswer(screen) else { return }
            let filter = screen.app.buttons["formReview.filter"].firstMatch
            guard screen.app.scrollUntilExists(filter, limit: 12) else { return screen.miss("FO-91: no filter") }
            screen.app.bringIntoView(filter, clearOf: screen.app.buttons["formReview.finish"])
            screen.strayed()
            screen.peek("FO-91", "formReview.filter")
            screen.filter("formReview.filter.changed", at: 1, in: "formReview.filter")
            screen.shot("FO-92", "formReview.filter")
        }
    }

    func walkFormReviewStates() {
        walkFormPage(["-uiFormBoardsState", "partial"]) { screen in
            guard openFormAnswer(screen) else { return }
            screen.tap("formReview.compareRow")
            screen.shot("FO-67", "formReview.compare.partial")
            screen.strayed()
            screen.tap("formReview.compare.close")
            _ = screen.app.element("formReview.compare.close").waitToVanish(timeout: 5)
            screen.back()
            screen.tap("formAnswers.row.B0A2D500-0000-4000-8000-000000000202")
            screen.shot("FO-68", "formReview.compareGap")
        }
        // Opening the answer reviews it (D231), so Finish is "Save note" and only shows once a note is written; a failed
        // save is a notice on the page, not an alert (D275).
        walkFormPage(["-uiFormFailure", "review"]) { screen in
            guard openFormAnswer(screen) else { return }
            screen.app.typeIntoNote("Pele mais sensível.", identifier: "formReview.note")
            screen.tap("formReview.finish")
            screen.shot("FO-69", bringing: "formReview.saveFailed")
        }
    }

    func walkFormRemember() {
        walkFormPage { screen in
            guard openFormAnswer(screen), openFormRemember(screen) else { return }
            screen.tap("formRemember.changeAnswer")
            screen.shot("FO-31", sunscreenQuestion(screen), named: "the questions")
            screen.tap(sunscreenQuestion(screen), named: "the question")
            _ = sunscreenQuestion(screen).waitToVanish(timeout: 5)
            screen.tap("formRemember.field.custom-routine")
            screen.strayed()
            screen.shot("FO-22", "formRemember.before")
            screen.tap("formRemember.newField")
            screen.shot("FO-72", "fieldEditor.saveButton")
            screen.strayed()
            screen.tap("fieldEditor.cancelButton")
            // The question hangs from Cancel in a popover, where the tree lists its button twice: one is enough.
            let discard = screen.app.buttons["fieldEditor.discardButton"].firstMatch
            if discard.waitToExist(timeout: 2) { screen.tap(discard, named: "discard") }
            screen.waits("formRemember.confirm")
            screen.tap("formRemember.confirm")
            // Each kept line has its own "See in About" on the one answer page (C1): the first is enough.
            let about = screen.app.buttons["formReview.seeAbout"].firstMatch
            guard screen.app.scrollUntilExists(about, limit: 12) else { return screen.miss("FO-73: not kept") }
            screen.app.bringIntoView(about, clearOf: screen.app.buttons["formReview.finish"])
            screen.shot("FO-73", "formReview.seeAbout")
            screen.tap("formReview.seeAbout")
            screen.shot("FC-71", bringing: "clientProfile.knowledge.field.custom-routine")
            screen.swipeDown()
            screen.segment("clientRecord.sections", 0)
            screen.shot("FC-72", bringing: "clientRecord.timeline.change.custom-routine")
        }
    }

    func walkFormRememberStates() {
        walkFormPage(["-uiFormBoardsState", "noFields"]) { screen in
            guard openFormAnswer(screen), openFormRemember(screen) else { return }
            screen.shot("FO-70", "formRemember.noFields")
        }
        walkFormPage(["-uiFormFailure", "update"]) { screen in
            guard openFormAnswer(screen), openFormRemember(screen) else { return }
            screen.tap("formRemember.changeAnswer")
            screen.tap(sunscreenQuestion(screen), named: "the question")
            _ = sunscreenQuestion(screen).waitToVanish(timeout: 5)
            screen.tap("formRemember.field.custom-routine")
            screen.tap("formRemember.confirm")
            screen.shot("FO-74", bringing: "formRemember.error")
        }
    }

    func walkFormsDark() {
        walkForms(["-uiDark"]) { screen in
            guard openForms(screen) else { return }
            screen.shot("FO-79", "forms.scroll")
            guard openFormPage(screen) else { return }
            screen.shot("FO-80", "formPage.header")
            guard openFormAnswer(screen) else { return }
            screen.shot("FO-81", "formReview.header")
        }
    }

    // MARK: - Steps

    /// The answer of the boards: how often she used sunscreen.
    private func sunscreenQuestion(_ screen: PrototypeWalk) -> XCUIElement {
        screen.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Com que frequência'")).firstMatch
    }
}
