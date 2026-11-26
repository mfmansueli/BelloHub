//
//  DataRequestProgressTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// JOURNEY-01 / D74: when the client can be told. A copy once the export was opened; a deletion only once none of its
/// server deletions is left in the outbound queue.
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

        #expect(progress.deletionWaits(pending: [second, UUID()]))
        #expect(!progress.canTell(isDeletion: true, pending: [second]))
        #expect(!progress.deletionWaits(pending: [UUID()]))
        #expect(progress.canTell(isDeletion: true, pending: []))
    }

    @Test("A client the server never had is told at once")
    func nothingOnTheServer() {
        var progress = DataRequestProgress()
        progress.noteDeletion(at: now, serverActions: [])
        #expect(progress.serverDeletionIDs == nil)
        #expect(!progress.deletionWaits(pending: [UUID()]))
        #expect(progress.canTell(isDeletion: true, pending: [UUID()]))
    }

    @Test("A progress saved before D74 still reads, with nothing to wait for")
    func oldProgressReads() throws {
        let data = Data(#"{"deletedAt": 800000000}"#.utf8)
        let progress = try JSONDecoder().decode(DataRequestProgress.self, from: data)
        #expect(progress.deletedAt != nil && progress.serverDeletionIDs == nil)
        #expect(progress.canTell(isDeletion: true, pending: [UUID()]))
    }
}
