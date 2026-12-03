//
//  PrototypeShotsUITests+Photos.swift
//  BelloHubUITests
//

import XCTest

/// FT: the camera (scripted, as in CameraUITests), a visit's photos and the before-and-after post.
extension PrototypeShotsUITests {
    private static let capture = "treatmentFlow.camera.captureButton"
    private static let take = "treatmentFlow.photos.takeButton"

    func walkCamera() {
        walkVisit { screen in
            screen.tap(Self.take)
            screen.shot("FT-01", Self.capture, timeout: 15)
        }
        walkVisit(["-uiCameraState", "tilted,zoom,lowLight"]) { screen in
            screen.tap(Self.take)
            screen.shot("FT-02", "treatmentFlow.camera.lowLight", timeout: 15)
            screen.tap("treatmentFlow.camera.flashToggle")
            _ = screen.app.element("treatmentFlow.camera.lowLight").waitToVanish(timeout: 5)
            screen.shot("FT-03", Self.capture)
            screen.tap(Self.capture)
            screen.shot("FT-04", "treatmentFlow.camera.reviewScreen")
            screen.peek("FT-23", "treatmentFlow.camera.reviewKind")
            screen.peek("FT-24", "treatmentFlow.camera.visibilityPicker")
            screen.strayed()
            screen.tap("treatmentFlow.camera.saveButton")
            screen.waits("treatmentFlow.form")
            screen.tap(Self.take)
            screen.shot("FT-06", "treatmentFlow.camera.matched", timeout: 15)
            screen.peek("FT-07", "treatmentFlow.camera.kindPicker")
        }
        walkVisit(["-uiCameraState", "tip"]) { screen in
            screen.app.takeScriptedVisitPhoto()
            screen.strayed()
            screen.tap(Self.take)
            let words = NSPredicate(format: "label CONTAINS %@", "contorno")
            let tip = screen.app.staticTexts.matching(words).firstMatch
            screen.shot("FT-08", tip, named: "the alignment tip", timeout: 15)
        }
    }

    func walkVisitPhotos() {
        walkVisit { screen in
            screen.app.takeScriptedVisitPhoto()
            screen.app.takeScriptedVisitPhoto()
            screen.strayed()
            let photo = screen.app.element(withPrefix: "treatmentFlow.photos.row.")
            screen.shot("FT-09", photo, named: "a photo in the form", timeout: 20)
        }
        walkProfile(["-uiRecordPhotos"]) { screen in
            screen.tap("clientRecord.visit.\(XCUIApplication.lockedRecordID)")
            screen.waits("visitDetail.overview")
            screen.shot("FT-10", bringing: "visitDetail.createPost")
        }
    }

    func walkPost() {
        walk(post(photos: 4, faces: "found")) { screen in
            guard screen.shot("FT-11", "photoPost.shareButton", timeout: 30) else { return }
            let templates = [
                ("sideBySide", "FT-12"), ("split", "FT-13"), ("carousel", "FT-14"), ("progress", "FT-15"),
                ("dark", "FT-16"), ("story", "FT-17")
            ]
            for (template, code) in templates {
                chooseTemplate(screen, template)
                screen.shot(code, "photoPost.template.\(template)")
            }
            // The editor opens on Square (FT-11); the Story template brings its own shape.
            chooseTemplate(screen, "sideBySide")
            for (index, code) in [(1, "FT-25"), (2, "FT-26")] {
                screen.segment("photoPost.format", index)
                screen.swipeDown()
                screen.shot(code, "photoPost.shareButton")
            }
        }
        walk(post(photos: 2, faces: "found")) { screen in
            guard screen.waits("photoPost.shareButton", timeout: 30) else { return }
            for (index, code) in [(1, "FT-18"), (2, "FT-19"), (3, "FT-20")] {
                screen.app.scrollAboveBottomBar(screen.app.element("photoPost.hide"))
                screen.segment("photoPost.hide", index)
                screen.swipeDown()
                screen.shot(code, prefix: "photoPost.preview.")
            }
        }
        walk(post(photos: 2, faces: "none")) { screen in
            guard screen.waits("photoPost.shareButton", timeout: 30) else { return }
            screen.app.scrollAboveBottomBar(screen.app.element("photoPost.hide"))
            screen.segment("photoPost.hide", 1)
            screen.shot("FT-21", "photoPost.hide.notFound")
        }
        walk(post(photos: 0, faces: "none")) { screen in
            screen.shot("FT-22", "photoPost.empty", timeout: 30)
        }
    }

    /// Create post, beside Compare in the client's photos: the latest before and after, with their days.
    func walkPostFromRecord() {
        walkProfile(["-uiRecordPhotos"]) { screen in
            showSection(screen, 1)
            screen.shot("FC-93", bringing: "clientRecord.photos.createLatestPost")
            screen.tap("clientRecord.photos.createLatestPost")
            screen.shot("FT-27", prefix: "photoPost.preview.", timeout: 20)
            let dates = screen.app.switches["photoPost.dates"]
            guard screen.app.scrollUntilExists(dates, limit: 8) else { return screen.miss("FT-28: no dates switch") }
            screen.app.scrollAboveBottomBar(dates)
            screen.app.flipSwitch("photoPost.dates")
            screen.swipeDown()
            screen.shot("FT-28", prefix: "photoPost.preview.")
        }
    }

    func walkPostSaving() {
        walk(post(photos: 2, faces: "found")) { screen in
            guard screen.waits("photoPost.shareButton", timeout: 30) else { return }
            screen.app.scrollAboveBottomBar(screen.app.buttons["photoPost.handle.addButton"])
            screen.tap("photoPost.handle.addButton")
            screen.shot("FT-29", "photoPost.handle.saveButton")
            screen.type("studio marina", "photoPost.handle.field")
            screen.tap("photoPost.handle.saveButton")
            _ = screen.app.buttons["photoPost.handle.saveButton"].waitToVanish(timeout: 8)
            screen.shot("FT-30", bringing: "photoPost.handle")
        }
        for (code, answer, toast) in [("FT-31", "saves", "done"), ("FT-32", "refuses", "problem")] {
            walk(post(photos: 2, faces: "found") + ["-uiPhotoLibrary", answer, "-uiToastHold"]) { screen in
                guard screen.waits("photoPost.shareButton", timeout: 30) else { return }
                screen.tap("photoPost.saveButton")
                screen.shot(code, "toast.message.\(toast)", timeout: 15)
            }
        }
    }

    // MARK: - Steps

    private func post(photos: Int, faces: String) -> [String] {
        ["-uiSeed", "clientWithHealth", "-uiRoute", "photoPost", "-uiPostPhotos", "\(photos)", "-uiFaces", faces]
    }

    private func chooseTemplate(_ screen: PrototypeWalk, _ template: String) {
        let button = screen.app.buttons["photoPost.template.\(template)"]
        guard screen.app.scrollUntilExists(button, limit: 6) else { return screen.miss("no template \(template)") }
        screen.app.bringIntoView(button)
        let strip = screen.app.element("photoPost.templates")
        for _ in 0..<4 where !button.isHittable && strip.exists { strip.swipeLeft() }
        screen.tap(button, named: template)
    }
}
