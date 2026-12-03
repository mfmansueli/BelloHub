//
//  VaultUpgradeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CryptoKit
import Foundation
import SwiftData
import Testing

/// What the app in the store today wrote, byte for byte as it writes it, opens in this version with everything intact
/// (M1), and saving it again loses nothing. The JSON is frozen here on purpose: it must not be made by today's types,
/// which already have the new optional keys.
@Suite("Vault upgrade from the version before records", .serialized)
@MainActor
struct VaultUpgradeTests {
    private let clientID = UUID()
    private let recordID = UUID()

    private var clientPlain: String {
        """
        {"createdAt":800000000,"id":"\(clientID.uuidString)","isArchived":false,"name":"Ana Costa",\
        "onlineBookingStopped":false,"phoneE164":"+5511981234410","remindersEnabled":true,"source":"manual",\
        "tagIDs":[],"updatedAt":800000000}
        """
    }

    private var clientSealed: String {
        """
        {"allergies":["Latex"],"fieldEntries":[{"key":"custom-skin","kind":"choice","name":"Skin type",\
        "value":"Mixed"}],"importantNote":"Warm water\\nNo fragrance","preferences":["Quiet"],\
        "recurringRequests":["Extra time"],"sensitivities":["Acids"]}
        """
    }

    private var templatePlain: String {
        """
        {"fields":[{"archivedOptions":["Very dry"],"customName":"Skin type","isOn":true,"isRequired":false,\
        "key":"custom-skin","kind":"choice","options":["Dry","Mixed"],"place":"client","profession":"esthetician",\
        "replacesCatalogAnswers":false,"serviceIDs":[],"showsInImportant":true}],\
        "id":"\(RecordTemplate.singletonID.uuidString)","intake":[],"updatedAt":800000000}
        """
    }

    private var recordPlain: String {
        """
        {"aiAssisted":false,"clientID":"\(clientID.uuidString)","createdAt":800000000,"finalizedAt":800000100,\
        "id":"\(recordID.uuidString)","lockedAt":800086500,"performedAt":799990000,"result":"good",\
        "serviceName":"Peel","source":"manual","status":"finalized"}
        """
    }

    private var recordSealed: String {
        """
        {"fieldEntries":[{"key":"custom-area","kind":"text","name":"Area","value":"Forehead"}],\
        "nextVisitReminder":"Start softer","productsUsed":["Lactic acid"],"reaction":"Mild stinging"}
        """
    }

    private func decoded<Value: VaultStorable>(_ type: Value.Type, _ plain: String, _ sealed: String?) throws -> Value {
        try VaultCoding.merge(type, plain: Data(plain.utf8), sensitive: sealed.map { Data($0.utf8) })
    }

    @Test("A client written before dated lines opens with every word, and saving her again keeps them all")
    func clientOpensIntact() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("upgrade-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let container = try VaultContainerFactory.make(storage: .file(directory.appendingPathComponent("vault.store")))
        let codec = VaultFieldCodec(keys: FixedKeyProvider(key: SymmetricKey(size: .bits256)))
        let context = ModelContext(container)
        let row = VaultItem(id: clientID, kindRaw: VaultKind.client.rawValue, createdAt: .now, updatedAt: .now)
        row.plain = Data(clientPlain.utf8)
        row.sealed = try codec.sealData(
            Data(clientSealed.utf8), model: VaultKind.client.rawValue, id: clientID, field: "sensitive"
        )
        row.textKey = "Ana Costa"
        context.insert(row)
        try context.save()

        let repository = SwiftDataClientRecordRepository(modelContainer: container, codec: codec)
        let client = try #require(try await repository.client(id: clientID))
        #expect(client.importantNote == "Warm water\nNo fragrance")
        #expect(client.rememberedLines == nil)
        #expect(client.allergies == ["Latex"] && client.sensitivities == ["Acids"])
        #expect(client.preferences == ["Quiet"] && client.recurringRequests == ["Extra time"])
        #expect(client.fieldEntries?.map(\.value) == ["Mixed"])
        #expect(RememberedLines.items(of: client).map(\.text) == ["Warm water\nNo fragrance"])

        let added = RememberedLines.adding("Mild stinging", since: .now, id: UUID(), to: client)
        try await repository.save(added)
        let again = try #require(try await repository.client(id: clientID))
        #expect(again.importantNote == client.importantNote && again.fieldEntries == client.fieldEntries)
        #expect(again.rememberedLines?.map(\.text) == ["Mild stinging"])
    }

    @Test("A visit written before opens with its own values, its day and its 24 hours")
    func visitOpensIntact() throws {
        let record = try decoded(TreatmentRecord.self, recordPlain, recordSealed)
        #expect(record.id == recordID && record.clientID == clientID)
        #expect(record.performedAt == Date(timeIntervalSinceReferenceDate: 799_990_000))
        #expect(record.lockedAt == Date(timeIntervalSinceReferenceDate: 800_086_500) && record.status == .finalized)
        #expect(record.productsUsed == ["Lactic acid"] && record.reaction == "Mild stinging")
        #expect(record.fieldEntries?.map(\.value) == ["Forehead"] && record.nextVisitReminder == "Start softer")
    }

    @Test("Her field list written before opens with every field, option and archived option")
    func templateOpensIntact() throws {
        let template = try decoded(RecordTemplate.self, templatePlain, nil)
        let field = try #require(template.fields.first)
        #expect(field.options == ["Dry", "Mixed"] && field.archivedOptions == ["Very dry"])
        #expect(field.isOn && field.place == .client && field.showsInImportant)
    }
}
