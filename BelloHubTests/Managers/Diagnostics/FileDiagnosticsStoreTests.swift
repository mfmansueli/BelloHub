//
//  FileDiagnosticsStoreTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("FileDiagnosticsStore")
struct FileDiagnosticsStoreTests {
    @Test("Saved reports come back, the folder is not backed up, and a missing file reads as none")
    func roundTrip() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "diagnostics-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = FileDiagnosticsStore(folder: folder)
        #expect(store.load().isEmpty)

        let report = DiagnosticReport(id: "a", receivedAt: Date(timeIntervalSince1970: 1_790_000_000),
                                      payload: Data(#"{"crashDiagnostics":[]}"#.utf8))
        try store.save([report])

        #expect(FileDiagnosticsStore(folder: folder).load() == [report])
        let values = try folder.resourceValues(forKeys: [.isExcludedFromBackupKey])
        #expect(values.isExcludedFromBackup == true)
    }
}
