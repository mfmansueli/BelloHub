//
//  ServiceEditorPartsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ServiceEditorParts")
struct ServiceEditorPartsTests {
    private func makeDraft(options: Int = 0, prep: Int = 0, processing: Bool = false) -> ServiceDraft {
        var draft = ServiceDraft()
        draft.options = (0..<options).map { ServiceOption(name: "Option \($0)", minutes: 30, position: $0) }
        draft.prepMinutes = prep
        draft.hasProcessing = processing
        return draft
    }

    @Test("A plain service draws no optional part and offers both")
    func plain() {
        let draft = makeDraft()
        #expect(ServiceEditorParts.shown(in: draft, added: []).isEmpty)
        #expect(ServiceEditorParts.offered(in: draft, added: []) == [.options, .extraTime])
    }

    @Test("What the service has is drawn and no longer offered")
    func filled() {
        let draft = makeDraft(options: 2, prep: 10)
        #expect(ServiceEditorParts.shown(in: draft, added: []) == [.options, .extraTime])
        #expect(ServiceEditorParts.offered(in: draft, added: []).isEmpty)
        #expect(ServiceEditorParts.has(.extraTime, in: makeDraft(processing: true)))
    }

    @Test("A part she added stays drawn while still empty")
    func added() {
        let draft = makeDraft()
        #expect(ServiceEditorParts.shown(in: draft, added: [.extraTime]) == [.extraTime])
        #expect(ServiceEditorParts.offered(in: draft, added: [.extraTime]) == [.options])
    }

    @Test("Removing a part clears only that part")
    func removing() {
        var draft = makeDraft(options: 2, prep: 10, processing: true)
        draft.optionChoice = .oneOrMore
        let noOptions = ServiceEditorParts.removing(.options, from: draft)
        #expect(noOptions.options.isEmpty && noOptions.optionChoice == .one && noOptions.prepMinutes == 10)
        let noTime = ServiceEditorParts.removing(.extraTime, from: draft)
        #expect(noTime.prepMinutes == 0 && noTime.cleanupMinutes == 0 && !noTime.hasProcessing)
        #expect(noTime.options.count == 2)
    }
}
