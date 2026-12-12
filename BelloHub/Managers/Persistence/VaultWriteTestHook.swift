//
//  VaultWriteTestHook.swift
//  BelloHub
//

#if DEBUG
import Foundation
import Synchronization

/// `-uiVaultWrites failClient`, `slowClient`, `failRecord` or `failAppointmentOnce`: once the seeds are in, saving a
/// client or a visit fails, or takes three seconds, so a UI test sees the busy and the "could not save" states; the
/// next change to an appointment (`AppointmentService`) fails once, so the appointment's level-3 notice and its Try
/// again can be seen (CV-AN4). Only in the in-memory vault the
/// UI tests run on: the real one has no hook.
enum VaultWriteTestHook: String {
    case failClient
    case slowClient
    case failRecord
    case failAppointmentOnce

    static let argument = "-uiVaultWrites"
    private static let armed = Mutex<VaultWriteTestHook?>(nil)

    static func armIfRequested(arguments: [String] = ProcessInfo.processInfo.arguments) {
        guard let flag = arguments.firstIndex(of: argument), arguments.indices.contains(flag + 1) else { return }
        armed.withLock { $0 = VaultWriteTestHook(rawValue: arguments[flag + 1]) }
    }

    static func beforeSavingClient() throws {
        switch armed.withLock({ $0 }) {
        case .failClient: throw VaultRepositoryError.unavailable
        // Only the vault's actor waits; the screen keeps going.
        case .slowClient: Thread.sleep(forTimeInterval: 3)
        case .failRecord, .failAppointmentOnce, nil: break
        }
    }

    static func beforeSavingRecord() throws {
        if armed.withLock({ $0 }) == .failRecord { throw VaultRepositoryError.unavailable }
    }

    /// The first change after the seeds fails; Try again then saves.
    static func beforeSavingAppointment() throws {
        let fails = armed.withLock { hook in
            guard hook == .failAppointmentOnce else { return false }
            hook = nil
            return true
        }
        if fails { throw VaultRepositoryError.unavailable }
    }
}
#endif
