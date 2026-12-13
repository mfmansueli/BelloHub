//
//  DeviceApprovalServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import os
import Testing

/// Both devices of a key request against one fake server (D348, security checklist 3-7): the numbers match, a swapped
/// key is refused for her, a cancelled Face ID seals nothing, and a key that opens none of her records is not kept.
@MainActor
@Suite("DeviceApprovalService")
struct DeviceApprovalServiceTests {
    private let seed = Data(repeating: 0x2A, count: KeyRequestCrypto.seedLength)
    private let userID = "user-1"
    /// The two devices read the request every few milliseconds here (`pollInterval`), not every 2 seconds as in the
    /// app: with the app's interval each test took 34-36 s beside the snapshot suites of a Fast run and five ran out of
    /// a 60 s wait in a loaded Full run (2026-12-13). A wait returns as soon as its condition holds; the patience only
    /// bounds a main actor kept busy by other suites.
    private static let patience: Duration = .seconds(60)
    private static let pollInterval: Duration = .milliseconds(10)

    private struct Device {
        let service: DeviceApprovalService
        let keys: KeyManager
        let store: InMemoryKeyStore
        let defaults: UserDefaults
        let suite: String
    }

    private func makeDevice(
        _ server: FakeKeyRequestServer, id: String, seed: Data?, opens: Bool = true,
        authenticator: FakeApprovalAuthenticator = FakeApprovalAuthenticator()
    ) -> Device {
        let store = InMemoryKeyStore(seed: seed)
        let keys = KeyManager(store: store)
        let suite = "DeviceApprovalServiceTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        let service = DeviceApprovalService(
            repository: server, secrets: InMemoryDeviceSecretStore(deviceID: id), keys: keys,
            keyCheck: FakeVaultKeyCheck(opens: opens), authenticator: authenticator, model: "iPhone18,1",
            defaults: defaults, pollInterval: Self.pollInterval
        )
        service.startListening(userId: userID)
        return Device(service: service, keys: keys, store: store, defaults: defaults, suite: suite)
    }

    private func clean(_ devices: Device...) {
        for device in devices {
            device.service.stopListening()
            device.defaults.removePersistentDomain(forName: device.suite)
        }
    }

    /// The new device asks; her device opens the notice and joins. Both reach the number.
    private func reachNumbers(new: Device, her: Device) async -> (String?, String?) {
        new.service.startAsking()
        await Wait.untilMain(timeout: Self.patience) {
            if case .waitingForJoin = new.service.askPhase { return true }
            return false
        }
        await her.service.refreshIncoming(tapped: true)
        await Wait.untilMain(timeout: Self.patience) {
            if case .comparing = new.service.askPhase, case .comparing = her.service.step { return true }
            return false
        }
        var newNumber: String?
        var herNumber: String?
        if case .comparing(let number, _) = new.service.askPhase { newNumber = number }
        if case .comparing(let number) = her.service.step { herNumber = number }
        return (newNumber, herNumber)
    }

    @Test func bothDevicesShowTheSameNumberAndTheKeyArrives() async throws {
        let server = FakeKeyRequestServer(fingerprint: SeedFingerprint.of(seed))
        let new = makeDevice(server, id: "new-device", seed: nil)
        let her = makeDevice(server, id: "her-device", seed: seed)
        defer { clean(new, her) }
        var arrived = false
        new.service.onKeyArrived = { arrived = true }

        let (newNumber, herNumber) = await reachNumbers(new: new, her: her)
        #expect(newNumber != nil)
        #expect(newNumber == herNumber)

        await her.service.approve()
        #expect(her.service.step == .approved)
        await Wait.untilMain(timeout: Self.patience) { arrived }
        #expect(arrived)
        #expect(try new.store.loadSeed() == seed)
        #expect(her.service.incoming != nil)
        #expect(try her.store.loadSeed() == seed)
    }

    @Test func aSwappedKeyFailsTheCheckAndIsRefusedForHer() async {
        let server = FakeKeyRequestServer(fingerprint: SeedFingerprint.of(seed))
        server.state.withLock { $0.tamperedPublicKey = Bytes32.encode(Data(repeating: 0x0F, count: 32)) }
        let new = makeDevice(server, id: "new-device", seed: nil)
        let her = makeDevice(server, id: "her-device", seed: seed)
        defer { clean(new, her) }

        new.service.startAsking()
        await Wait.untilMain(timeout: Self.patience) {
            if case .waitingForJoin = new.service.askPhase { return true }
            return false
        }
        await her.service.refreshIncoming(tapped: true)
        await Wait.untilMain(timeout: Self.patience) { her.service.step == .checkFailed }
        #expect(her.service.step == .checkFailed)
        #expect(server.removed.contains("new-device"))
    }

    @Test func aCancelledFaceIDSealsNothing() async {
        let server = FakeKeyRequestServer(fingerprint: SeedFingerprint.of(seed))
        let authenticator = FakeApprovalAuthenticator(.cancelled)
        let new = makeDevice(server, id: "new-device", seed: nil)
        let her = makeDevice(server, id: "her-device", seed: seed, authenticator: authenticator)
        defer { clean(new, her) }

        _ = await reachNumbers(new: new, her: her)
        await her.service.approve()
        #expect(authenticator.asks == 1)
        #expect(server.answers == 0)
        if case .comparing = her.service.step {} else {
            Issue.record("expected the number to stay, got \(her.service.step)")
        }
    }

    @Test func anIPhoneWithoutPasscodeCannotApprove() async {
        let server = FakeKeyRequestServer(fingerprint: SeedFingerprint.of(seed))
        let new = makeDevice(server, id: "new-device", seed: nil)
        let her = makeDevice(
            server, id: "her-device", seed: seed, authenticator: FakeApprovalAuthenticator(.unavailable)
        )
        defer { clean(new, her) }

        _ = await reachNumbers(new: new, her: her)
        await her.service.approve()
        #expect(her.service.step == .cannotApprove)
        #expect(server.answers == 0)
    }

    @Test func refusingRemovesTheAskingDeviceWhichDropsItsCopy() async {
        let server = FakeKeyRequestServer(fingerprint: SeedFingerprint.of(seed))
        let new = makeDevice(server, id: "new-device", seed: nil)
        let her = makeDevice(server, id: "her-device", seed: seed)
        defer { clean(new, her) }
        var removedAsRefused: Bool?
        new.service.onRemovedHere = { removedAsRefused = $0 }

        _ = await reachNumbers(new: new, her: her)
        await her.service.refuse()
        #expect(her.service.step == .refused)
        await Wait.untilMain(timeout: Self.patience) { removedAsRefused != nil }
        #expect(removedAsRefused == true)
    }

    @Test func aKeyWithHerFingerprintThatOpensNoRecordIsNotKept() async throws {
        let server = FakeKeyRequestServer(fingerprint: SeedFingerprint.of(seed))
        let new = makeDevice(server, id: "new-device", seed: nil, opens: false)
        defer { clean(new) }

        #expect(await !new.service.acceptSeed(seed))
        #expect(try new.store.loadSeed() == nil)
    }

    @Test func aKeyThatIsNotTheAccountsIsNotKept() async throws {
        let server = FakeKeyRequestServer(fingerprint: SeedFingerprint.of(seed))
        let new = makeDevice(server, id: "new-device", seed: nil)
        defer { clean(new) }

        #expect(await !new.service.acceptSeed(Data(repeating: 0x01, count: KeyRequestCrypto.seedLength)))
        #expect(try new.store.loadSeed() == nil)
        #expect(await !new.service.useRecoveryKey("not a key"))
        #expect(await new.service.useRecoveryKey(RecoveryKeyCode.encode(seed)))
        #expect(try new.store.loadSeed() == seed)
    }

    @Test func thisIPhoneCannotRemoveItself() async {
        let server = FakeKeyRequestServer(fingerprint: nil, devices: [
            AccountDevice(deviceId: "her-device", model: "iPhone16,1", firstSeenAt: nil, lastSeenAt: nil),
            AccountDevice(deviceId: "old-device", model: "iPhone14,5", firstSeenAt: nil, lastSeenAt: nil)
        ])
        let her = makeDevice(server, id: "her-device", seed: seed)
        defer { clean(her) }

        await her.service.loadDevices()
        #expect(her.service.devices.first?.deviceId == "her-device")
        #expect(await !her.service.remove(her.service.devices[0]))
        #expect(await her.service.remove(her.service.devices[1]))
        #expect(server.removed == ["old-device"])
        #expect(her.service.devices.map(\.deviceId) == ["her-device"])
    }
}
