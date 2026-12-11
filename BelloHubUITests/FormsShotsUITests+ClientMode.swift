//
//  FormsShotsUITests+ClientMode.swift
//  BelloHubUITests
//

import XCTest

/// Client mode (F9b to F9h): a form one question at a time with its signature, a consent with the signature on its
/// own screen and the selfie, a photo request, and the idle lock. Opened from Documents › Add, as the owner would.
extension FormsShotsUITests {
    private static let clientModeSeeds = ["-uiClientMode", "-uiCamera", "scripted"]

    func walkClientModeForm() {
        walkRecord(Self.clientModeSeeds) { screen in
            guard openClientMode("clientRecord.documents.fillForm", Self.inPersonFormID, screen) else { return }
            screen.shot(code("F9b"), "clientMode.question")
            screen.tap("clientMode.option.1")
            screen.tap("clientMode.continue")
            screen.shot(code("F9b-text"), "clientMode.text")
            screen.tap("clientMode.continue")
            screen.shot(code("F9b-signature"), bringing: "clientMode.signature.open")
            screen.type("Ana Costa", "clientMode.signature.name")
            screen.app.dismissKeyboard()
            sign(screen, padCode: nil)
            screen.shot(code("F9b-signed"), bringing: "clientMode.finish")
            screen.tap("clientMode.finish")
            screen.shot(code("F9f-form"), "clientMode.done", timeout: 15)
        }
    }

    func walkClientModeConsent() {
        walkRecord(Self.clientModeSeeds) { screen in
            guard openClientMode("clientRecord.documents.signConsent", Self.inPersonConsentID, screen) else { return }
            screen.shot(code("F9e"), "clientMode.consent")
            let tick = screen.app.switches["clientMode.agree"].firstMatch
            if screen.app.scrollUntilExists(tick) {
                screen.app.scrollUntilHittable(tick)
                screen.tap(tick, named: "clientMode.agree")
            } else {
                screen.miss("F9e: no I agree")
            }
            screen.type("Ana Costa", "clientMode.name")
            screen.app.dismissKeyboard()
            screen.shot(code("F9e-ready"), bringing: "clientMode.signature.open")
            sign(screen, padCode: "F9e-assinar")
            screen.shot(code("F9e-selfie"), "clientMode.selfie.title")
            screen.tap("clientMode.selfie.take")
            screen.shot(code("F9e-feito"), "clientMode.selfie.thumbnail", timeout: 15)
            screen.tap("clientMode.sign")
            screen.shot(code("F9f"), "clientMode.done", timeout: 15)
            screen.tap("clientMode.done.handBack")
            if screen.app.element("clientMode").waitToVanish(timeout: 15) {
                screen.shot(code("F9f-kept"), "clientRecord.documents")
            } else {
                screen.miss("F9f: Hand back did not close client mode")
            }
        }
    }

    /// The care moments' form asks for photos (F9c).
    func walkClientModePhoto() {
        walkRecord(Self.clientModeSeeds + ["-uiCareMoments"]) { screen in
            guard openClientMode("clientRecord.documents.fillForm", Self.photoFormID, screen) else { return }
            screen.shot(code("F9c"), prefix: "clientMode.")
            let take = screen.app.element("clientMode.photo.take.1")
            for _ in 0..<4 where !take.exists {
                guard screen.app.buttons["clientMode.continue"].exists else { break }
                screen.tap("clientMode.continue")
            }
            screen.shot(code("F9c-photo"), "clientMode.photo.take.1")
            screen.tap("clientMode.photo.take.1")
            screen.shot(code("F9c-taken"), "clientMode.photo.redo.1", timeout: 15)
        }
    }

    /// F9h: idle for a few seconds (instead of two minutes) locks it.
    func walkClientModeIdle() {
        walkRecord(Self.clientModeSeeds + ["-uiClientModeIdle", "6"]) { screen in
            guard openClientMode("clientRecord.documents.signConsent", Self.inPersonConsentID, screen) else { return }
            screen.shot(code("F9h"), "clientMode.locked", timeout: 20)
        }
    }

    // MARK: - Steps

    private func openClientMode(_ choice: String, _ formID: String, _ screen: PrototypeWalk) -> Bool {
        guard addDocument(choice, screen) else { return false }
        return screen.tap("clientMode.choose.\(formID)", timeout: 15) && screen.waits("clientMode.header", timeout: 15)
    }

    /// The signature's own screen: a picture of it when asked, a line drawn, Done.
    private func sign(_ screen: PrototypeWalk, padCode: String?) {
        guard screen.tap("clientMode.signature.open") else { return }
        let pad = screen.app.element("clientMode.signature.pad")
        guard pad.waitToExist(timeout: 10) else { return screen.miss("no signature screen") }
        if let padCode { screen.shot(code(padCode), "clientMode.signature.pad") }
        let start = pad.coordinate(withNormalizedOffset: CGVector(dx: 0.15, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: pad.coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.4)))
        if let padCode { screen.shot(code("\(padCode)-drawn"), "clientMode.signature.done") }
        screen.tap("clientMode.signature.done")
        _ = pad.waitToVanish(timeout: 10)
    }
}
