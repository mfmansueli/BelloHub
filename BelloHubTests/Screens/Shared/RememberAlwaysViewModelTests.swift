//
//  RememberAlwaysViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("RememberAlwaysViewModel", .serialized)
struct RememberAlwaysViewModelTests {
    private struct World {
        let repository: InMemoryClientRecordRepository
        let model: RememberAlwaysViewModel
        let client: Client
        let record: TreatmentRecord
        let probe: SettingsToastProbe

        func storedClient() async -> Client? { await repository.client(id: client.id) }
    }

    private let visitDay = TestClock.days(-3)

    private func makeWorld(client: Client = makeListedClient(name: "Ana Costa")) async throws -> World {
        let repository = InMemoryClientRecordRepository(clock: { TestClock.now })
        _ = try await repository.save(client)
        let record = TreatmentRecord(
            clientID: client.id, serviceName: "Peel", createdAt: TestClock.now, performedAt: visitDay,
            productsUsed: ["Lactic acid"], reaction: "Mild stinging"
        )
        try await repository.save(record)
        let probe = SettingsToastProbe()
        let model = makeModel(record.id, repository, probe)
        await model.load()
        return World(repository: repository, model: model, client: client, record: record, probe: probe)
    }

    private func makeModel(
        _ recordID: UUID, _ repository: any ClientRecordRepository, _ probe: SettingsToastProbe
    ) -> RememberAlwaysViewModel {
        RememberAlwaysViewModel(
            recordID: recordID, repository: repository,
            formatters: Formatters(locale: Locale(identifier: "en_US"), timeZone: .gmt, currencyCode: "USD"),
            locale: Locale(identifier: "en"), toasts: probe.service
        )
    }

    @Test("Nothing comes chosen: she taps what is worth remembering, or nothing")
    func nothingChosen() async throws {
        let world = try await makeWorld()
        #expect(world.model.candidates.map(\.value) == ["Mild stinging", "Lactic acid"])
        #expect(!world.model.candidates.contains(where: world.model.isRemembered))
        #expect(await world.storedClient()?.rememberedLines == nil)
    }

    @Test("One tap writes one line dated on the visit's day, and the visit is not touched")
    func oneTap() async throws {
        let world = try await makeWorld()
        let candidate = try #require(world.model.candidates.first)
        await world.model.tapAsync(candidate)

        let line = try #require(await world.storedClient()?.rememberedLines?.first)
        #expect(line.text.hasSuffix("Mild stinging"))
        #expect(line.since == visitDay && line.recordID == world.record.id)
        #expect(world.model.isRemembered(candidate) && world.model.lastLine == line)
        #expect(await world.repository.record(id: world.record.id) == world.record)
        #expect(!world.probe.spoken.contains { $0.contains("Ana") })
    }

    @Test("A visit with no day of its own takes the day of its booking, not the day it was written")
    func bookingDay() async throws {
        let world = try await makeWorld()
        let booking = makeAppointment(clientID: world.client.id, daysFromNow: -9)
        await world.repository.save(booking)
        let late = TreatmentRecord(
            clientID: world.client.id, appointmentID: booking.id, serviceName: "Peel", createdAt: TestClock.now,
            reaction: "Slight redness"
        )
        try await world.repository.save(late)
        let model = makeModel(late.id, world.repository, world.probe)
        await model.load()
        await model.tapAsync(try #require(model.candidates.first))
        #expect(await world.storedClient()?.rememberedLines?.map(\.since) == [booking.startsAt])
    }

    @Test("Tapping it again, or Undo, takes the line out")
    func undo() async throws {
        let world = try await makeWorld()
        let first = try #require(world.model.candidates.first)
        let second = try #require(world.model.candidates.last)
        await world.model.tapAsync(first)
        await world.model.tapAsync(first)
        #expect(await world.storedClient()?.rememberedLines == nil)
        #expect(!world.model.isRemembered(first))

        await world.model.tapAsync(second)
        await world.model.undoAsync()
        #expect(await world.storedClient()?.rememberedLines == nil)
        #expect(!world.model.isRemembered(second) && world.model.lastLine == nil)
        #expect(world.probe.message == ClientRecordToast.forgotten.message)
    }

    @Test("What was remembered is not offered the next time")
    func notOfferedTwice() async throws {
        let world = try await makeWorld()
        await world.model.tapAsync(try #require(world.model.candidates.first))
        let again = makeModel(world.record.id, world.repository, world.probe)
        await again.load()
        #expect(again.candidates.map(\.value) == ["Lactic acid"])
    }

    @Test("Her own words are kept too, and the same words are not kept twice")
    func ownWords() async throws {
        let world = try await makeWorld()
        #expect(await world.model.write("  Leave the serum on for less time "))
        #expect(await world.model.write("leave the serum on for less time"))
        #expect(await world.storedClient()?.rememberedLines?.map(\.text) == ["Leave the serum on for less time"])
    }

    @Test("A failure says so, changes nothing, and Try again does what she asked")
    func failure() async throws {
        let world = try await makeWorld()
        let candidate = try #require(world.model.candidates.first)
        await world.repository.setFailsClientWrites(true)
        await world.model.tapAsync(candidate)
        #expect(world.model.failed == .add(line: candidate.line, candidateID: candidate.id))
        #expect(!world.model.isRemembered(candidate))
        #expect(await world.repository.record(id: world.record.id) == world.record)
        #expect(await world.storedClient()?.rememberedLines == nil)
        #expect(await !world.model.write("Something else"))

        await world.repository.setFailsClientWrites(false)
        await world.model.tapAsync(candidate)
        #expect(world.model.failed == nil && world.model.isRemembered(candidate))
    }

    @Test("A visit that could not be read says so and is read again; one that is gone says nothing")
    func reading() async throws {
        let keys = FailingKeyProvider()
        let repository = SwiftDataClientRecordRepository(
            modelContainer: try VaultContainerFactory.make(storage: .inMemory), codec: VaultFieldCodec(keys: keys),
            clock: { TestClock.now }
        )
        let client = makeListedClient(name: "Ana Costa")
        _ = try await repository.save(client)
        let record = TreatmentRecord(
            clientID: client.id, serviceName: "Peel", createdAt: TestClock.now, reaction: "Mild stinging"
        )
        try await repository.save(record)
        let probe = SettingsToastProbe()
        let model = makeModel(record.id, repository, probe)
        keys.fail(after: 0)
        await model.load()
        #expect(model.loadFailed && model.candidates.isEmpty)
        keys.fail(after: nil)
        await model.load()
        #expect(!model.loadFailed && model.candidates.map(\.value) == ["Mild stinging"])

        let gone = makeModel(UUID(), repository, probe)
        await gone.load()
        #expect(!gone.loadFailed && gone.candidates.isEmpty)
    }

    @Test("A line never writes back an older copy of the client")
    func keepsOtherChanges() async throws {
        let world = try await makeWorld()
        var changed = world.client
        changed.allergies = ["Latex"]
        _ = try await world.repository.save(changed)
        await world.model.tapAsync(try #require(world.model.candidates.first))
        let stored = try #require(await world.storedClient())
        #expect(stored.allergies == ["Latex"] && stored.rememberedLines?.count == 1)
    }
}
