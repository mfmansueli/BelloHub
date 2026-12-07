//
//  FakeClientRegistrar.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// A registration gate a ViewModel test scripts: the outcome it returns, and every client it was asked to register.
@MainActor
final class FakeClientRegistrar: ClientRegistering {
    var usage = RegistrationUsage.unknown
    var outcome = RegistrationOutcome.registered
    var importResult = ClientImportResult()
    /// The clients the fake says are already in her list; nil makes `knownClients()` throw `knownError`.
    var known: [Client]? = []
    var knownError: any Error = VaultRepositoryError.unavailable
    /// When set, `importClients` throws it instead of answering.
    var importError: (any Error)?
    private(set) var knownReads = 0
    private(set) var registered: [Client] = []
    private(set) var imported: [[Client]] = []
    private(set) var refreshCount = 0

    func refreshUsage() async {
        refreshCount += 1
    }

    /// What `needsPlanForNewClient()` answers (D61); a test flips it to play a purchase.
    var needsPlan = false

    func needsPlanForNewClient() async -> Bool { needsPlan }

    func register(_ client: Client) async throws -> RegistrationOutcome {
        registered.append(client)
        return outcome
    }

    func knownClients() async throws -> [Client] {
        knownReads += 1
        guard let known else { throw knownError }
        return known
    }

    func importClients(_ clients: [Client]) async throws -> ClientImportResult {
        imported.append(clients)
        if let importError { throw importError }
        return importResult
    }
}
