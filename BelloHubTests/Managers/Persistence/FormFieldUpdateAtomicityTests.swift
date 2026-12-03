//
//  FormFieldUpdateAtomicityTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// R02: a client field and the answer's trail are one write. Whatever step of it fails, neither changes, now or in the
/// next write of the same vault.
@Suite("Form field update, one write", .serialized)
struct FormFieldUpdateAtomicityTests {
    private let clock = MutableClock()

    private func makeUpdate(
        before: String? = "Mild soap", after: String = "Mild soap; SPF daily", id: UUID = makeID(900)
    ) -> FormFieldUpdate {
        FormFieldUpdate(
            before: before.map { makeFieldEntry(value: $0) }, after: makeFieldEntry(value: after), at: formsNow,
            operationID: id
        )
    }

    private func seed(_ repository: any ClientRecordRepository) async throws -> (Client, FormResponse) {
        var client = makeClient(name: "Ana Costa")
        client.fieldEntries = [makeFieldEntry(value: "Mild soap")]
        _ = try await repository.save(client)
        let response = makeFormResponse(clientID: client.id)
        _ = try await repository.importFormResponse(response)
        return (client, response)
    }

    private func fieldValue(_ repository: any ClientRecordRepository, _ clientID: UUID) async throws -> String? {
        try await repository.client(id: clientID)?.fieldEntries?.first?.value
    }

    private func trail(_ repository: any ClientRecordRepository, _ clientID: UUID) async throws -> [FormFieldUpdate] {
        try await repository.formResponses(for: clientID).first?.fieldUpdates ?? []
    }

    @Test("The field and its trail are written together", arguments: RepositoryFlavor.allCases)
    func writesBoth(flavor: RepositoryFlavor) async throws {
        let repository = try flavor.make(clock: clock)
        let (client, response) = try await seed(repository)
        let outcome = try await repository.apply(makeUpdate(), clientID: client.id, responseID: response.id)
        #expect(try await fieldValue(repository, client.id) == "Mild soap; SPF daily")
        #expect(try await trail(repository, client.id) == [makeUpdate()])
        #expect(outcome.response.decision == .updateField)
        #expect(outcome.client.fieldEntries?.first?.value == "Mild soap; SPF daily")
    }

    @Test("The same operation again changes nothing", arguments: RepositoryFlavor.allCases)
    func retryIsOneUpdate(flavor: RepositoryFlavor) async throws {
        let repository = try flavor.make(clock: clock)
        let (client, response) = try await seed(repository)
        _ = try await repository.apply(makeUpdate(), clientID: client.id, responseID: response.id)
        _ = try await repository.apply(makeUpdate(), clientID: client.id, responseID: response.id)
        #expect(try await trail(repository, client.id).count == 1)
    }

    @Test("A field that changed meanwhile is left as it is", arguments: RepositoryFlavor.allCases)
    func changedMeanwhile(flavor: RepositoryFlavor) async throws {
        let repository = try flavor.make(clock: clock)
        let (client, response) = try await seed(repository)
        await #expect(throws: FormFieldUpdateError.changedMeanwhile) {
            try await repository.apply(
                makeUpdate(before: "Something she saw long ago"), clientID: client.id, responseID: response.id
            )
        }
        #expect(try await fieldValue(repository, client.id) == "Mild soap")
        #expect(try await trail(repository, client.id).isEmpty)
    }

    @Test("Whatever step fails, neither is written, and the next write does not bring half of it back")
    func failureAtEveryStep() async throws {
        var succeeded = false
        for uses in 0..<12 where !succeeded {
            let keys = FailingKeyProvider()
            let repository = SwiftDataClientRecordRepository(
                modelContainer: try VaultContainerFactory.make(storage: .inMemory),
                codec: VaultFieldCodec(keys: keys), clock: { formsNow }
            )
            let (client, response) = try await seed(repository)
            keys.fail(after: uses)
            do {
                _ = try await repository.apply(makeUpdate(), clientID: client.id, responseID: response.id)
                succeeded = true
            } catch {}
            keys.fail(after: nil)
            // An unrelated write saves whatever was left in the context.
            _ = try await repository.save(makeClient(name: "Bia Lima"))
            let value = try await fieldValue(repository, client.id)
            let updates = try await trail(repository, client.id)
            if succeeded {
                #expect(value == "Mild soap; SPF daily" && updates.count == 1)
            } else {
                #expect(value == "Mild soap" && updates.isEmpty, "failed after \(uses) uses of the key")
            }
        }
        #expect(succeeded, "the loop reached the write that works, so every step before it was tried")
    }
}
