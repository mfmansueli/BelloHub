//
//  ImportProblemTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import SwiftUI
import Testing

/// Which message a failed import shows (2026-12-07: every failure said "check your iPhone's storage", on an iPhone
/// with plenty of it, when the real cause was a key that could not open her list).
@Suite("ImportProblem")
struct ImportProblemTests {
    @Test("A list this iPhone's key cannot open says so, never storage")
    func unreadableList() {
        #expect(ImportProblem.saving(VaultRepositoryError.unreadable) == .listUnreadable)
        #expect(ImportProblem.reading(VaultRepositoryError.unreadable) == .listUnreadable)
    }

    @Test("A store that is not open says the import is not available, before and after Import")
    func storeNotOpen() {
        #expect(ImportProblem.saving(VaultRepositoryError.unavailable) == .unavailable)
        #expect(ImportProblem.reading(VaultRepositoryError.unavailable) == .unavailable)
    }

    @Test("Only a real out-of-space error speaks of storage, also when SwiftData wraps it")
    func outOfSpace() {
        #expect(ImportProblem.saving(CocoaError(.fileWriteOutOfSpace)) == .storageFull)
        #expect(ImportProblem.saving(NSError(domain: NSPOSIXErrorDomain, code: Int(ENOSPC))) == .storageFull)
        let sqliteFull = NSError(domain: "NSSQLiteErrorDomain", code: 13)
        let wrapped = NSError(domain: NSCocoaErrorDomain, code: 134_030, userInfo: [NSUnderlyingErrorKey: sqliteFull])
        #expect(ImportProblem.saving(wrapped) == .storageFull)
        let flagged = NSError(domain: NSCocoaErrorDomain, code: 134_030, userInfo: ["NSSQLiteErrorDomain": 13])
        #expect(ImportProblem.saving(flagged) == .storageFull)
    }

    @Test("Anything else asks her to try again: a lock in the middle, a write the store refused")
    func otherFailures() {
        #expect(ImportProblem.saving(VaultError.locked) == .saveFailed)
        #expect(ImportProblem.saving(NSError(domain: NSCocoaErrorDomain, code: 134_030)) == .saveFailed)
        #expect(ImportProblem.saving(VaultRepositoryError.notFound) == .saveFailed)
    }

    @Test("Reading the list for the preview stays quiet about a passing failure, since Import reads it again")
    func passingReadFailure() {
        #expect(ImportProblem.reading(VaultError.locked) == nil)
        #expect(ImportProblem.reading(CocoaError(.fileWriteOutOfSpace)) == nil)
    }

    @Test("Storage and a failed save share the title; each has its own way out")
    func wording() {
        #expect(ImportProblem.storageFull.title == ImportProblem.saveFailed.title)
        #expect(ImportProblem.storageFull.message != ImportProblem.saveFailed.message)
        #expect(ImportProblem.listUnreadable.message != ImportProblem.storageFull.message)
    }
}
