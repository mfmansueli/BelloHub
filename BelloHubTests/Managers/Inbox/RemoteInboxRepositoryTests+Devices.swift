//
//  RemoteInboxRepositoryTests+Devices.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import os
import Testing

/// `registerDevice` (SEC-16, D345): the only way a push token reaches the server, with this install's id and model;
/// an install her other device removed hears so and drops its copy.
@Suite("RemoteInboxRepository devices")
struct RemoteInboxRepositoryDevicesTests {
    private let client = FakeCallableClient()
    private var repository: RemoteInboxRepository {
        RemoteInboxRepository(
            client: client, firestore: FakeFirestoreClient(), device: InMemoryDeviceSecretStore(deviceID: "dev-1")
        )
    }

    @Test("Registering sends the install's id and model, in the server's schema")
    func registerSendsDeviceAndModel() async throws {
        client.answer("registerDevice", with: "{}")

        try await repository.registerDevice(fcmToken: "token-1", locale: "pt-BR")

        let call = try #require(client.calls.first)
        #expect(call.function == "registerDevice")
        #expect(try ServerContract.violations(of: call.body, for: call.function).isEmpty)
        #expect(call.object["deviceId"] as? String == "dev-1")
        #expect((call.object["model"] as? String)?.isEmpty == false)
        #expect(call.object["fcmToken"] as? String == "token-1")
    }

    @Test("A removed install is told so: it posts the removal for the root to drop its copy")
    func removedInstallPostsRemoval() async throws {
        client.fail("registerDevice", with: .unexpected(code: "DEVICE_REMOVED"))
        let posted = OSAllocatedUnfairLock(initialState: false)
        let observer = NotificationCenter.default.addObserver(
            forName: .deviceRemovedHere, object: nil, queue: nil
        ) { _ in posted.withLock { $0 = true } }
        defer { NotificationCenter.default.removeObserver(observer) }

        await #expect(throws: (any Error).self) {
            try await repository.registerDevice(fcmToken: "token-1", locale: nil)
        }
        #expect(posted.withLock { $0 })
    }
}
