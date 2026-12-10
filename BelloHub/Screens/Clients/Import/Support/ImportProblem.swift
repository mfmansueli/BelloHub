//
//  ImportProblem.swift
//  BelloHub
//

import Foundation

/// What went wrong in the import, in the words she sees: a line that says what happened and one that says what to do
/// next (docs/01-PRODUCT.md voice), never a system error. Which vault error becomes which problem is
/// `ImportProblem.saving(_:)` (`ImportProblem+Error.swift`).
enum ImportProblem: Equatable, Sendable {
    /// The file could not be opened or is too large to be a client list.
    case fileUnreadable
    /// The file is in iCloud and not on this iPhone yet: the same words as every importer (`CoordinatedFileError`).
    case fileInICloud(CoordinatedFileError)
    /// The file opened but has no rows under the header.
    case fileEmpty
    /// A restriction on this iPhone keeps apps out of the contacts.
    case contactsRestricted
    /// The iPhone has no space left for the import. Only a real out-of-space error says so (2026-12-07: every failure
    /// used to say "check your iPhone's storage", on an iPhone with plenty of it).
    case storageFull
    /// Her list could not be opened with the key on this iPhone (`VaultRepositoryError.unreadable`): nothing is
    /// imported, since nobody can be checked against it, and opening the app again asks for the right key.
    case listUnreadable
    /// Anything else that stopped the save (the app locked meanwhile, a write that failed): trying again is the way.
    case saveFailed
    /// The vault is not open, or the region table did not load. Should never happen in a built app.
    case unavailable

    var title: LocalizedStringResource {
        switch self {
        case .fileUnreadable, .fileInICloud: "import.problem.fileUnreadable.title"
        case .fileEmpty: "import.problem.fileEmpty.title"
        case .contactsRestricted: "import.problem.contactsRestricted.title"
        case .storageFull, .saveFailed: "import.problem.importFailed.title"
        case .listUnreadable: "import.problem.listUnreadable.title"
        case .unavailable: "import.problem.unavailable.title"
        }
    }

    var message: LocalizedStringResource {
        switch self {
        case .fileUnreadable: "import.problem.fileUnreadable.message"
        case .fileInICloud(let reason): reason.notice
        case .fileEmpty: "import.problem.fileEmpty.message"
        case .contactsRestricted: "import.problem.contactsRestricted.message"
        case .storageFull: "import.problem.importFailed.message"
        case .listUnreadable: "import.problem.listUnreadable.message"
        case .saveFailed: "import.problem.saveFailed.message"
        case .unavailable: "import.problem.unavailable.message"
        }
    }
}
