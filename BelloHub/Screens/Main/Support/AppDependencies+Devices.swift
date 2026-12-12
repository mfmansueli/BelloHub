//
//  AppDependencies+Devices.swift
//  BelloHub
//

import CryptoKit
import Foundation

extension AppDependencies {
    /// Devices and keys (multi-device step 6): the key-request server, this install's id in the Keychain, and a check
    /// of the records a seed opens (the same check the lock makes, D201).
    static func makeLiveDevices(
        _ client: any CallableClient, _ tokens: SessionIDTokenProvider, keys keyManager: KeyManager,
        vault: VaultService, defaults: UserDefaults
    ) -> (DeviceApprovalService, RecoveryKeyManager) {
        let devices = DeviceApprovalService(
            repository: RemoteDeviceApprovalRepository(
                client: client, firestore: URLSessionFirestoreClient(tokens: tokens)
            ),
            keys: keyManager,
            keyCheck: VaultKeyCheckService(vault: vault, keys: keyManager, defaults: defaults),
            defaults: defaults
        )
        return (devices, RecoveryKeyManager(keys: keyManager, defaults: defaults))
    }

    #if DEBUG
    /// A UI-test launch plays the other device in memory (`UITestDeviceApprovalRepository`), with fixed values for
    /// this device's temporary key and random values, so the number on screen is known to the test.
    static func makeUITestDevices(
        options: LaunchOptions, keys keyManager: KeyManager, vault: VaultService, defaults: UserDefaults
    ) -> (DeviceApprovalService, RecoveryKeyManager) {
        let secrets = InMemoryDeviceSecretStore(deviceID: "00000000-0000-4000-8000-0000000000b1")
        let thisDeviceID = (try? secrets.deviceID()) ?? ""
        let devices = DeviceApprovalService(
            repository: UITestDeviceApprovalRepository(
                scenario: options.devices.scenario ?? "devices", seed: uiTestSeed, thisDeviceID: thisDeviceID
            ),
            secrets: secrets,
            keys: keyManager,
            keyCheck: VaultKeyCheckService(vault: vault, keys: keyManager, defaults: defaults),
            authenticator: UITestApprovalAuthenticator(),
            randomBytes: { Data(repeating: 0x02, count: $0) },
            makeKeyPair: {
                (try? Curve25519.KeyAgreement.PrivateKey(rawRepresentation: Data(repeating: 0x05, count: 32)))
                    ?? Curve25519.KeyAgreement.PrivateKey()
            },
            model: "iPhone18,1",
            defaults: defaults
        )
        let recoveryKey = RecoveryKeyManager(
            saver: UITestRecoveryKeySaver(declines: options.devices.recoveryKey == "decline"), keys: keyManager,
            defaults: defaults
        )
        return (devices, recoveryKey)
    }
    #endif
}
