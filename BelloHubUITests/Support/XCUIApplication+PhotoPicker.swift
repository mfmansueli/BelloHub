//
//  XCUIApplication+PhotoPicker.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// Chooses the first photo of the simulator's library in the system photo picker the circle's menu opened
    /// (`<menu>.library`). The picker runs outside the app, so its grid is found by what it shows; false when no photo
    /// came within the timeout (the test then says it cannot check this automatically).
    @MainActor
    func pickFirstLibraryPhoto(timeout: TimeInterval = 20) -> Bool {
        let candidates = [
            images.matching(NSPredicate(format: "label BEGINSWITH 'Photo' OR label BEGINSWITH 'Foto'")).firstMatch,
            scrollViews.images.firstMatch,
            collectionViews.cells.firstMatch
        ]
        guard XCUIElement.poll(timeout: timeout, { candidates.contains { $0.exists && $0.isHittable } }),
              let photo = candidates.first(where: { $0.exists && $0.isHittable }) else { return false }
        photo.tap()
        return true
    }
}
