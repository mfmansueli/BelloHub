//
//  FormUITestFailure.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// What a UI test makes fail with `-uiFormFailure <name>`, so the screens that say it can be opened. DEBUG only.
enum FormUITestFailure: String {
    /// The answers cannot be counted.
    case counts
    /// A finished review does not reach the vault.
    case review
    /// Keeping an answer in a field does not reach the vault.
    case update
    /// The server cannot be reached for a form link.
    case offline
    /// Her booking page is not online yet.
    case notPublished

    struct Asked: Error {}

    private static let asked: String? = {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-uiFormFailure"), arguments.indices.contains(index + 1) else {
            return nil
        }
        return arguments[index + 1]
    }()

    var isAsked: Bool { Self.asked == rawValue }

    func throwIfAsked() throws {
        if isAsked { throw Asked() }
    }
}
#endif
