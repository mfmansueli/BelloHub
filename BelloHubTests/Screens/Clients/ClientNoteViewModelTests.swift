//
//  ClientNoteViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("ClientNoteViewModel", .serialized)
struct ClientNoteViewModelTests {
    private struct World {
        let repository: InMemoryClientRecordRepository
        let model: ClientNoteViewModel
        let client: Client
        let probe: SettingsToastProbe

        func stored() async -> Client? { await repository.client(id: client.id) }
    }

    private func makeLine(_ text: String, daysAgo: Int = 20) -> RememberedLine {
        RememberedLine(text: text, since: TestClock.days(-daysAgo), recordID: UUID())
    }

    private func makeWorld(note: String? = "Warm water", lines: [RememberedLine]? = nil) async throws -> World {
        let repository = InMemoryClientRecordRepository(clock: { TestClock.now })
        var client = makeListedClient(name: "Ana Costa", importantNote: note)
        client.rememberedLines = lines
        _ = try await repository.save(client)
        let probe = SettingsToastProbe()
        let model = ClientNoteViewModel(
            clientID: client.id, repository: repository, toasts: probe.service, now: { TestClock.now }
        )
        await model.load()
        return World(repository: repository, model: model, client: client, probe: probe)
    }

    @Test("The text kept before lines had dates is one line without a date, and stays as it was")
    func undatedText() async throws {
        let line = makeLine("Mild stinging")
        let world = try await makeWorld(lines: [line])
        #expect(world.model.items == [.note("Warm water"), .line(line)])
        #expect(!world.model.isChanged)
        #expect(await world.model.save())
        #expect(await world.stored()?.importantNote == "Warm water")
    }

    @Test("A client with nothing yet opens ready to write")
    func readyToWrite() async throws {
        let world = try await makeWorld(note: nil)
        #expect(world.model.items.isEmpty && world.model.newLine?.isEmpty == true && !world.model.isChanged)
        world.model.newLine = " Prefers silence "
        #expect(await world.model.save())
        let line = try #require(await world.stored()?.rememberedLines?.first)
        #expect(line.text == "Prefers silence" && line.since == TestClock.now && line.recordID == nil)
    }

    @Test("A corrected line keeps the day it has been true since; an emptied one leaves")
    func corrections() async throws {
        let line = makeLine("Mild stinging")
        let other = makeLine("Loves mint")
        let world = try await makeWorld(lines: [line, other])
        world.model.texts[line.id.uuidString] = "Stinging for an hour"
        world.model.texts[other.id.uuidString] = "  "
        #expect(world.model.isChanged)
        #expect(await world.model.save())
        let stored = try #require(await world.stored()?.rememberedLines)
        #expect(stored.map(\.text) == ["Stinging for an hour"])
        #expect(stored.first?.since == line.since && stored.first?.recordID == line.recordID)
    }

    @Test("Taking a line out is done at once, with Undo that puts it back where it was")
    func removeAndUndo() async throws {
        let lines = [makeLine("One"), makeLine("Two"), makeLine("Three")]
        let world = try await makeWorld(lines: lines)
        await world.model.removeAsync(.line(lines[1]))
        #expect(await world.stored()?.rememberedLines?.map(\.text) == ["One", "Three"])
        #expect(world.probe.message == ClientRecordToast.removed.message)
        #expect(world.probe.actionTitle == .undo)

        world.probe.tapAction()
        #expect(await Wait.untilMain { world.model.items.count == 4 })
        #expect(await world.stored()?.rememberedLines == lines)
    }

    @Test("Undo still puts the line back after the sheet is closed, and a failed one says so with Try again")
    func undoAfterClosing() async throws {
        let lines = [makeLine("One"), makeLine("Two")]
        let world = try await makeWorld(lines: lines)
        var model: ClientNoteViewModel? = ClientNoteViewModel(
            clientID: world.client.id, repository: world.repository, toasts: world.probe.service
        )
        await model?.load()
        await model?.removeAsync(.line(lines[0]))
        // The sheet is gone, with the only owner of its model.
        model = nil
        await world.repository.setFailsClientWrites(true)
        world.probe.tapAction()
        #expect(await Wait.untilMain { world.probe.message == ClientRecordToast.notRestored.message })
        #expect(await world.stored()?.rememberedLines == [lines[1]])
        #expect(world.probe.kind == .problem && world.probe.actionTitle == .tryAgain)

        await world.repository.setFailsClientWrites(false)
        world.probe.tapAction()
        #expect(await Wait.until { await world.stored()?.rememberedLines == lines })
    }

    @Test("Tapping the trash again while the first one is saved does nothing")
    func removeTwice() async throws {
        let lines = [makeLine("One"), makeLine("Two")]
        let world = try await makeWorld(lines: lines)
        async let first: Void = world.model.removeAsync(.line(lines[1]))
        async let second: Void = world.model.removeAsync(.line(lines[1]))
        _ = await (first, second)
        world.probe.tapAction()
        #expect(await Wait.until { await world.stored()?.rememberedLines == lines })
    }

    @Test("A failed save says so and keeps what she typed")
    func failedSave() async throws {
        let line = makeLine("Mild stinging")
        let world = try await makeWorld(lines: [line])
        world.model.texts[line.id.uuidString] = "Stinging for an hour"
        world.model.newLine = "Loves mint"
        await world.repository.setFailsClientWrites(true)
        #expect(await !world.model.save())
        #expect(world.model.hasFailed && world.model.isChanged)
        #expect(await world.stored()?.rememberedLines == [line])

        await world.repository.setFailsClientWrites(false)
        #expect(await world.model.save())
        #expect(await world.stored()?.rememberedLines?.map(\.text) == ["Stinging for an hour", "Loves mint"])
    }

    @Test("Nothing changed, nothing is written")
    func nothingChanged() async throws {
        let world = try await makeWorld()
        await world.repository.setFailsClientWrites(true)
        #expect(await world.model.save())
    }

    @Test("A save never writes back an older copy of the client")
    func keepsOtherChanges() async throws {
        let world = try await makeWorld()
        var changed = world.client
        changed.allergies = ["Latex"]
        _ = try await world.repository.save(changed)
        world.model.newLine = "Loves mint"
        #expect(await world.model.save())
        #expect(await world.stored()?.allergies == ["Latex"])
    }
}
