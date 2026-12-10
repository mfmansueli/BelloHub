//
//  ServiceEditorModeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ServiceEditorMode")
struct ServiceEditorModeTests {
    @Test("A row waiting for its value opens the form on the value")
    func opensOnTheValue() {
        let waiting = Service(name: "Glow", durationMinutes: 60, priceAmount: nil, priceDisplay: .show)
        #expect(ServiceEditorMode.opening(waiting) == .editValue(waiting))
        #expect(ServiceEditorMode.opening(waiting).focusesValue)
        #expect(ServiceEditorMode.opening(waiting).service == waiting)
    }

    @Test("A row with a value, or one that needs none, opens plainly")
    func opensPlainly() {
        let priced = Service(name: "Peel", durationMinutes: 60, priceAmount: 90, priceDisplay: .show)
        let onRequest = Service(name: "Protocol", durationMinutes: 90, priceDisplay: .onRequest)
        #expect(ServiceEditorMode.opening(priced) == .edit(priced))
        #expect(ServiceEditorMode.opening(onRequest) == .edit(onRequest))
        #expect(!ServiceEditorMode.opening(priced).focusesValue)
    }

    @Test("Opening on the value is a different sheet from a plain edit, so the form is built fresh")
    func distinctIDs() {
        let service = Service(name: "Glow", durationMinutes: 60)
        #expect(ServiceEditorMode.edit(service).id != ServiceEditorMode.editValue(service).id)
        #expect(ServiceEditorMode.addInCategory("Face").category == "Face")
    }

    @Test("A package waiting for its value opens its form on the value too")
    func package() {
        let waiting = Service(name: "Six peels", durationMinutes: 60, priceDisplay: .show)
        #expect(PackageEditorMode.opening(waiting).focusesValue)
        let priced = Service(name: "Six peels", durationMinutes: 60, priceAmount: 400, priceDisplay: .show)
        #expect(!PackageEditorMode.opening(priced).focusesValue)
    }
}
