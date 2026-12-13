//
//  DataRequestProgressTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// JOURNEY-01 / D74: when the client can be told. A copy once the export was opened; a deletion only once none of its
/// server deletions is left in the outbound queue or was refused by the server.
@Suite("DataRequestProgress")
struct DataRequestProgressTests {
    private let now = Date(timeIntervalSince1970: 1_790_000_000)

    @Test("A copy can be told once the export was opened")
    func copyAfterExport() {
        var progress = DataRequestProgress()
        #expect(!progress.canTell(isDeletion: false, pending: []))
        progress.note(.exported, at: now)
        #expect(progress.canTell(isDeletion: false, pending: []))
    }

    @Test("A deletion is not told after the export alone: the data is still there")
    func deletionNotAfterExport() {
        var progress = DataRequestProgress()
        progress.note(.exported, at: now)
        #expect(!progress.canTell(isDeletion: true, pending: []))
    }

    @Test("While a server deletion is still queued the deletion waits and is not told")
    func deletionWaitsForTheServer() {
        let first = UUID()
        let second = UUID()
        var progress = DataRequestProgress()
        progress.noteDeletion(at: now, serverActions: [first, second])

        #expect(progress.deletion(pending: [second, UUID()]) == .waiting)
        #expect(!progress.canTell(isDeletion: true, pending: [second]))
        #expect(progress.deletion(pending: [UUID()]) != .waiting)
        #expect(progress.canTell(isDeletion: true, pending: []))
    }

    @Test("A client the server never had is told at once")
    func nothingOnTheServer() {
        var progress = DataRequestProgress()
        progress.noteDeletion(at: now, serverActions: [])
        #expect(progress.serverDeletionIDs == nil)
        #expect(progress.deletion(pending: [UUID()]) != .waiting)
        #expect(progress.canTell(isDeletion: true, pending: [UUID()]))
    }

    @Test("A deletion the server refused is failed, not told, until tried again and confirmed")
    func failedRetriedConfirmed() {
        let first = UUID()
        let second = UUID()
        var progress = DataRequestProgress()
        progress.noteDeletion(at: now, serverActions: [first, second])
        #expect(progress.deletion(pending: [first, second]) == .waiting)

        // The first went through; the second was refused for good (it leaves the queue).
        let noted = progress.noteDeletionFailed(second)
        let other = progress.noteDeletionFailed(UUID())
        #expect(noted)
        #expect(!other, "an action of another request is not this one's")
        #expect(progress.deletion(pending: []) == .failed)
        #expect(!progress.canTell(isDeletion: true, pending: []))
        #expect(progress.deletion(pending: []) != .waiting)

        // Try again: it is back in the queue with the same id.
        progress.noteRetried([second])
        #expect(progress.failedDeletionIDs == nil)
        #expect(progress.deletion(pending: [second]) == .waiting)
        #expect(!progress.canTell(isDeletion: true, pending: [second]))

        // The server took it.
        #expect(progress.deletion(pending: []) == .confirmed)
        #expect(progress.canTell(isDeletion: true, pending: []))
    }

    @Test("A refusal outweighs a wait, and a new deletion starts with none refused")
    func refusalOutweighsWait() {
        let first = UUID()
        let second = UUID()
        var progress = DataRequestProgress()
        progress.noteDeletion(at: now, serverActions: [first, second])
        progress.noteDeletionFailed(first)
        #expect(progress.deletion(pending: [second]) == .failed)

        progress.noteDeletion(at: now, serverActions: [])
        #expect(progress.failedDeletionIDs == nil)
        #expect(progress.deletion(pending: []) == .confirmed)
    }

    @Test("A progress saved before D74 still reads, with nothing to wait for")
    func oldProgressReads() throws {
        let data = Data(#"{"deletedAt": 800000000}"#.utf8)
        let progress = try JSONDecoder().decode(DataRequestProgress.self, from: data)
        #expect(progress.deletedAt != nil && progress.serverDeletionIDs == nil)
        #expect(progress.canTell(isDeletion: true, pending: [UUID()]))
    }

    @Test("A progress saved before the refusals were kept still reads, with none refused")
    func progressWithoutFailuresReads() throws {
        let id = UUID()
        let data = Data(#"{"deletedAt": 800000000, "serverDeletionIDs": ["\#(id.uuidString)"]}"#.utf8)
        let progress = try JSONDecoder().decode(DataRequestProgress.self, from: data)
        #expect(progress.failedDeletionIDs == nil)
        #expect(progress.deletion(pending: [id]) == .waiting)
        #expect(progress.deletion(pending: []) == .confirmed)
    }

    @Test("SEC-04: whether the typed number was hers on file is kept with the deletion and survives a relaunch")
    func typedPhoneOnFileIsKept() throws {
        var progress = DataRequestProgress()
        progress.noteDeletion(at: now, serverActions: [], typedPhoneOnFile: true)
        let read = try JSONDecoder().decode(DataRequestProgress.self, from: try JSONEncoder().encode(progress))
        #expect(read.typedPhoneOnFile == true)
        let older = try JSONDecoder().decode(DataRequestProgress.self, from: Data("{}".utf8))
        #expect(older.typedPhoneOnFile == nil, "a progress saved before reads, with no Tell to the typed number")
    }
}
