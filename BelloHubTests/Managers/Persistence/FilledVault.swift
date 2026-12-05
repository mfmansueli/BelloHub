//
//  FilledVault.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Everything wave 8 keeps in the vault, for one client: what she remembers and her fields, her forms with a draft, a
/// link and an answer with her note (M2).
struct FilledVault {
    let client: Client
    let draftID = makeID(91)

    init(at now: Date) {
        var client = Client(name: "Ana Costa", createdAt: now, importantNote: "Skin reacts to heat")
        client.rememberedLines = [RememberedLine(id: makeID(700), text: "Reaction: mild stinging", since: now)]
        client.fieldEntries = [
            RecordFieldEntry(key: "custom-a", name: "During the visit", kind: .choice, value: "Prefers silence")
        ]
        self.client = client
    }

    func save(in repository: any ClientRecordRepository) async throws {
        _ = try await repository.save(client)
        try await repository.save(makeSkinForm())
        try await repository.save(CustomFormDraft(
            form: CustomForm(formID: draftID, title: "Half done", createdAt: formsNow), baseVersion: nil,
            openQuestion: nil, openIndicator: nil, updatedAt: formsNow
        ))
        try await repository.save(makeFormLink(clientID: client.id))
        let answer = makeFormResponse(clientID: client.id)
        _ = try await repository.importFormResponse(answer)
        try await repository.update(
            FormReviewRules.reviewed(answer, note: "Asked about sun", decision: .historyOnly, now: formsNow),
            basedOn: answer
        )
    }

    /// All of it is there, as it was saved.
    func expectWhole(in repository: any ClientRecordRepository) async throws {
        let stored = try #require(try await repository.allClients().first)
        #expect(stored.rememberedLines == client.rememberedLines)
        #expect(stored.fieldEntries == client.fieldEntries)
        #expect(stored.importantNote == client.importantNote)
        #expect(try await repository.customForms().map(\.formID) == [makeID(1)])
        #expect(try await repository.customFormDrafts().map(\.id) == [draftID])
        #expect(try await repository.formLinks().map(\.clientID) == [client.id])
        #expect(try await repository.formResponses(for: client.id).map(\.note) == ["Asked about sun"])
    }

    /// None of it is left.
    func expectGone(in repository: any ClientRecordRepository) async throws {
        #expect(try await repository.allClients().isEmpty)
        #expect(try await repository.customForms().isEmpty)
        #expect(try await repository.customFormDrafts().isEmpty)
        #expect(try await repository.formLinks().isEmpty)
        #expect(try await repository.formResponses(for: client.id).isEmpty)
        #expect(try await repository.formResponseCounts().isEmpty)
    }
}
