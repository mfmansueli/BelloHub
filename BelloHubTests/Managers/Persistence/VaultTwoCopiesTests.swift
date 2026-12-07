//
//  VaultTwoCopiesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CryptoKit
import Foundation
import SwiftData
import Testing

/// Two iPhones that write the same record before either has the other's leave two copies of it in iCloud (D205, D207;
/// the owner's stores held two profiles, two booking setups and two of each built-in quick reply on 2026-12-07). Two
/// real stores with one key stand for the two iPhones; `arrive(from:)` is iCloud bringing one's items to the other.
@Suite("Vault: two copies of one record", .serialized)
@MainActor
struct VaultTwoCopiesTests {
    private struct IPhone {
        let repository: SwiftDataClientRecordRepository
        let container: ModelContainer
        let directory: URL

        /// Every item of `other` lands here as its own row, as CloudKit does with records it did not have.
        func arrive(from other: IPhone) throws {
            let source = ModelContext(other.container)
            let target = ModelContext(container)
            for item in try source.fetch(FetchDescriptor<VaultItem>()) {
                let copy = VaultItem(id: item.id, kindRaw: item.kindRaw, createdAt: item.createdAt,
                                     updatedAt: item.updatedAt)
                copy.ownerID = item.ownerID
                copy.secondaryID = item.secondaryID
                copy.dateA = item.dateA
                copy.dateB = item.dateB
                copy.textKey = item.textKey
                copy.statusRaw = item.statusRaw
                copy.plain = item.plain
                copy.sealed = item.sealed
                target.insert(copy)
            }
            try target.save()
        }

        func copies(_ kind: VaultKind) throws -> Int {
            let raw = kind.rawValue
            return try ModelContext(container).fetchCount(FetchDescriptor<VaultItem>(
                predicate: #Predicate { $0.kindRaw == raw }
            ))
        }
    }

    private let key = SymmetricKey(size: .bits256)
    private let clock = MutableClock()

    private func makeIPhone() throws -> IPhone {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("two-copies-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let container = try VaultContainerFactory.make(storage: .file(directory.appendingPathComponent("v.store")))
        let clock = self.clock
        let repository = SwiftDataClientRecordRepository(
            modelContainer: container, codec: VaultFieldCodec(keys: FixedKeyProvider(key: key)), clock: { clock.now }
        )
        return IPhone(repository: repository, container: container, directory: directory)
    }

    private func remove(_ phones: IPhone...) {
        phones.forEach { try? FileManager.default.removeItem(at: $0.directory) }
    }

    @Test("A reply she changed wins over the built-in ones a new iPhone writes later")
    func startersLose() async throws {
        let first = try makeIPhone()
        let second = try makeIPhone()
        defer { remove(first, second) }
        let starters = BuiltInQuickReply.allCases.map { $0.reply(in: .en, now: clock.now) }
        try await first.repository.saveStarters(starters)
        var mine = try #require(starters.first)
        mine.text = "See you soon, my dear"
        clock.advance(by: 60)
        try await first.repository.save(mine)

        clock.advance(by: 86_400)
        try await second.repository.saveStarters(starters)
        try first.arrive(from: second)

        #expect(try first.copies(.quickReply) == starters.count * 2)
        let replies = try await first.repository.quickReplies()
        #expect(replies.count == starters.count)
        #expect(replies.first { $0.id == mine.id }?.text == "See you soon, my dear")
    }

    @Test("Starters never replace a reply already stored")
    func startersKeepWhatIsThere() async throws {
        let phone = try makeIPhone()
        defer { remove(phone) }
        var mine = BuiltInQuickReply.confirm.reply(in: .en, now: clock.now)
        mine.text = "Mine"
        try await phone.repository.save(mine)

        try await phone.repository.saveStarters([BuiltInQuickReply.confirm.reply(in: .en, now: clock.now)])

        #expect(try await phone.repository.quickReplies().map(\.text) == ["Mine"])
    }

    @Test("A setup finished on a new iPhone later never replaces the record template she changed")
    func setupTemplateLoses() async throws {
        let first = try makeIPhone()
        let second = try makeIPhone()
        defer { remove(first, second) }
        let mine = RecordTemplate(
            fields: [RecordFieldSetting(profession: .esthetician, key: "custom-1", customName: "Mood", isOn: true)],
            intake: [], updatedAt: clock.now
        )
        try await first.repository.save(mine)

        clock.advance(by: 86_400)
        var draft = makeDraft(professions: [.esthetician])
        draft.selectedServiceKeys = ["est.glow"]
        try await second.repository.saveOnboarding(
            OnboardingBuilder.build(draft: draft, catalog: makeSetupCatalog(), now: clock.now)
        )
        try first.arrive(from: second)

        #expect(try first.copies(.recordTemplate) == 2)
        #expect(try await first.repository.recordTemplate()?.fields == mine.fields)
    }

    @Test("A booking filed on both iPhones before either had the other's is one client and one visit (D208)")
    func bookingFiledTwice() async throws {
        let first = try makeIPhone()
        let second = try makeIPhone()
        defer { remove(first, second) }
        let booking = makeIncomingBooking(id: "9sRLPoW3HNk9C0TPF0Gr", status: .confirmed)
        for phone in [first, second] {
            let plan = BookingImporter.plan(bookings: [booking], appointments: [], clients: [], services: [],
                                            now: clock.now)
            for client in plan.newClients { try await phone.repository.save(client) }
            for visit in plan.appointments { try await phone.repository.save(visit) }
            clock.advance(by: 5)
        }
        try first.arrive(from: second)

        #expect(try first.copies(.client) == 2)
        #expect(try await first.repository.allClients().count == 1)
        #expect(try await first.repository.linkedAppointments().count == 1)
    }

    @Test("A shared value set on both iPhones before either had the other's is one value: the later one (D210)")
    func sharedEntryTwice() async throws {
        let first = try makeIPhone()
        let second = try makeIPhone()
        defer { remove(first, second) }
        try await first.repository.save([SharedEntry(namespace: "sendQueue.decision", key: "reminder.v1",
                                                     payload: Data("first".utf8), updatedAt: clock.now)])
        clock.advance(by: 60)
        try await second.repository.save([SharedEntry(namespace: "sendQueue.decision", key: "reminder.v1",
                                                      payload: Data("second".utf8), updatedAt: clock.now)])
        try first.arrive(from: second)

        let entries = try await first.repository.sharedEntries(namespace: "sendQueue.decision")
        #expect(entries.map(\.payload) == [Data("second".utf8)])
        #expect(try await first.repository.sharedEntries(namespace: "followUp.decision").isEmpty)

        try await first.repository.save([SharedEntry(namespace: "sendQueue.decision", key: "reminder.v1",
                                                     payload: Data("late".utf8), updatedAt: clock.now - 3_600)])
        try await first.repository.save([SharedEntry(
            namespace: "sendQueue.decision", key: "reminder.v1", payload: Data("carried".utf8),
            updatedAt: VaultDuplicates.starterDate(at: clock.now)
        )])
        #expect(try await first.repository.sharedEntries(namespace: "sendQueue.decision").map(\.payload)
            == [Data("second".utf8)], "an older write and a carried-over copy never replace the later decision")
    }

    @Test("Deleting a record deletes every copy of it, so an older one never comes back")
    func deleteEveryCopy() async throws {
        let first = try makeIPhone()
        let second = try makeIPhone()
        defer { remove(first, second) }
        let tag = BelloHub.Tag(id: UUID(), name: "Regular", colorToken: "rose", position: 0)
        try await first.repository.save(tag)
        clock.advance(by: 60)
        var renamed = tag
        renamed.name = "Regular client"
        try await second.repository.save(renamed)
        try first.arrive(from: second)
        #expect(try await first.repository.tags().map(\.name) == ["Regular client"])

        try await first.repository.deleteTag(id: tag.id)

        #expect(try await first.repository.tags().isEmpty)
        #expect(try first.copies(.tag) == 0)
    }
}
