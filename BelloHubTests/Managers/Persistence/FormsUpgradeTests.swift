//
//  FormsUpgradeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CryptoKit
import Foundation
import SwiftData
import Testing

/// M1: a store written before drafts, archiving, pending links and the update's operation id opens with every form,
/// link and answer as it was, and the new parts work on top of it.
@Suite("Forms upgrade", .serialized)
struct FormsUpgradeTests {
    private let store: URL
    private let codec = VaultFieldCodec(keys: FixedKeyProvider(key: SymmetricKey(size: .bits256)))
    private let clientID = makeID(500)

    init() throws {
        store = FileManager.default.temporaryDirectory.appendingPathComponent("forms-upgrade-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: store, withIntermediateDirectories: true)
    }

    private func makeContainer() throws -> ModelContainer {
        try VaultContainerFactory.make(storage: .file(store.appendingPathComponent("vault.store")))
    }

    private func insert(
        _ kind: VaultKind, id: UUID, plain: String, sealed: String? = nil, owner: UUID, secondary: UUID? = nil,
        textKey: String? = nil, in context: ModelContext
    ) throws {
        let written = Date(timeIntervalSinceReferenceDate: 811_692_800)
        let row = VaultItem(id: id, kindRaw: kind.rawValue, createdAt: written, updatedAt: written)
        row.plain = Data(plain.utf8)
        row.sealed = try sealed.map {
            try codec.sealData(Data($0.utf8), model: kind.rawValue, id: id, field: "sensitive")
        }
        row.ownerID = owner
        row.secondaryID = secondary
        row.dateA = written
        row.textKey = textKey
        context.insert(row)
    }

    /// The store as that version left it, with its own bytes.
    private func writeOldStore() throws {
        let context = ModelContext(try makeContainer())
        let client = makeClient(id: clientID, name: "Ana")
        let split = try VaultCoding.split(client)
        try insert(
            .client, id: clientID, plain: try #require(String(bytes: split.plain, encoding: .utf8)),
            sealed: split.sensitive.flatMap { String(bytes: $0, encoding: .utf8) }, owner: clientID, in: context
        )
        try insert(
            .customForm, id: CustomForm.id(formID: makeID(1), version: 2), plain: FormsWrittenByVersion1.form,
            owner: makeID(1), textKey: "v2", in: context
        )
        try insert(
            .formLink, id: makeID(30), plain: FormsWrittenByVersion1.link, owner: clientID, secondary: makeID(1),
            in: context
        )
        try insert(
            .formLink, id: makeID(31), plain: FormsWrittenByVersion1.healthLink, owner: clientID, in: context
        )
        try insert(
            .formResponse, id: makeID(40), plain: FormsWrittenByVersion1.response,
            sealed: FormsWrittenByVersion1.responseSealed, owner: clientID, secondary: makeID(1), textKey: "item-1",
            in: context
        )
        try context.save()
    }

    @Test("Every form, link and answer is there, as it was")
    func opens() async throws {
        defer { try? FileManager.default.removeItem(at: store) }
        try writeOldStore()
        let repository = SwiftDataClientRecordRepository(modelContainer: try makeContainer(), codec: codec)

        let form = try #require(try await repository.customForms().first)
        #expect(form.formID == makeID(1) && form.version == 2 && form.isUsed && !form.isArchived)
        #expect(form.questions.map(\.text) == ["How does your skin feel?", "Anything else?"])
        #expect(form.indicators.first?.ranges.map(\.note) == ["", "Ask about products"])
        #expect(try await repository.customFormDrafts().isEmpty)

        let links = try await repository.formLinks()
        #expect(Set(links.map(\.id)) == [makeID(30), makeID(31)])
        let answered = try #require(links.first { $0.id == makeID(30) })
        #expect(answered.sharedVia == .whatsApp && answered.answerID == makeID(40) && !answered.isPending)
        #expect(FormLinkRules.state(of: answered, now: answered.createdAt) == .answered)
        let open = try #require(links.first { $0.id == makeID(31) })
        #expect(FormLinkRules.state(of: open, now: open.createdAt) == .created)

        let answer = try #require(try await repository.formResponses(for: clientID).first)
        #expect(answer.answers.map(\.value) == [choices(12), .text("Sun lately")])
        #expect(answer.note == "Asked about sun" && answer.decision == .updateField && !answer.isNew)
        #expect(answer.fieldUpdates?.first?.after.value == "Gel" && answer.fieldUpdates?.first?.operationID == nil)
        #expect(try await repository.formResponseCounts() == [makeID(1): 1])
    }

    @Test("Archiving, a draft and turning a link off work on it, and nothing old is rewritten")
    func newPartsWorkOnIt() async throws {
        defer { try? FileManager.default.removeItem(at: store) }
        try writeOldStore()
        let repository = SwiftDataClientRecordRepository(modelContainer: try makeContainer(), codec: codec)
        let form = try #require(try await repository.customForms().first)
        try await repository.save(CustomFormRules.archived(form, at: formsNow))
        try await repository.save(CustomFormDraft(
            form: form, baseVersion: 2, openQuestion: nil, openIndicator: nil, updatedAt: formsNow
        ))
        let open = try #require(try await repository.formLinks().first { $0.id == makeID(31) })
        let asked = open.createdAt.addingTimeInterval(60)
        try await repository.save(FormLinkRules.cancelRequested(open, now: asked))

        let reopened = SwiftDataClientRecordRepository(modelContainer: try makeContainer(), codec: codec)
        let kept = try #require(try await reopened.customForms().first)
        #expect(kept.isArchived && kept.content == form.content && kept.usedAt == form.usedAt)
        #expect(try await reopened.customFormDrafts().map(\.baseVersion) == [2])
        let links = try await reopened.formLinks()
        #expect(links.count == 2 && links.contains { $0.id == makeID(31) && $0.cancelRequestedAt == asked })
        #expect(try await reopened.formResponses(for: clientID).first?.note == "Asked about sun")
    }

    @Test("What was already there is still written with the same names, so an older iPhone can read it")
    func sameNames() throws {
        func names(_ data: Data) throws -> Set<String> {
            Set(try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any]).keys)
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .deferredToDate
        let form = try decoder.decode(CustomForm.self, from: Data(FormsWrittenByVersion1.form.utf8))
        #expect(try names(VaultCoding.split(form).plain) == names(Data(FormsWrittenByVersion1.form.utf8)))
        let link = try decoder.decode(FormLink.self, from: Data(FormsWrittenByVersion1.link.utf8))
        #expect(try names(VaultCoding.split(link).plain) == names(Data(FormsWrittenByVersion1.link.utf8)))
    }
}
