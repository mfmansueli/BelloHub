//
//  CoordinatedFileReadingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("CoordinatedFileReading")
struct CoordinatedFileReadingTests {
    private let url = URL(fileURLWithPath: "/tmp/form.pdf")

    @Test func aFileOnThisIPhoneIsReadThroughTheCoordinator() async throws {
        let reader = CoordinatedFileReader(coordinator: FakeFileCoordinator(outcome: .reads))
        let name = try await reader.read(url) { $0.lastPathComponent }
        #expect(name == "form.pdf")
    }

    @Test func anICloudFileOfflineSaysItNeedsTheInternet() async {
        let offline = NSError(domain: NSCocoaErrorDomain, code: NSUbiquitousFileUnavailableError)
        let reader = CoordinatedFileReader(coordinator: FakeFileCoordinator(outcome: .fails(offline)))
        await #expect(throws: CoordinatedFileError.needsDownload) { try await reader.read(url) { $0 } }
    }

    @Test func aDownloadPastTheTimeoutSaysItNeedsTheInternet() async {
        let reader = CoordinatedFileReader(
            coordinator: FakeFileCoordinator(outcome: .neverFinishes), timeout: .milliseconds(50)
        )
        await #expect(throws: CoordinatedFileError.needsDownload) { try await reader.read(url) { $0 } }
    }

    @Test func theImportersOwnErrorPassesUnchanged() async {
        let reader = CoordinatedFileReader(coordinator: FakeFileCoordinator(outcome: .reads))
        await #expect(throws: ImportFileError.tooLarge) {
            try await reader.read(url) { _ in throw ImportFileError.tooLarge }
        }
    }
}
