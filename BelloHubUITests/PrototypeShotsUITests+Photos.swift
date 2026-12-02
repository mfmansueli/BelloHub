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
            screen.scrolled("FT-05")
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
            screen.segment("photoPost.format", 2)
            screen.swipeDown()
            screen.shot("FT-25", "photoPost.shareButton")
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
