//
//  DeviceApprovalService.swift
//  BelloHub
//

import CryptoKit
import Foundation
import Observation
import Security

/// Her vault key on a new device (multi-device step 6, D340-D348, API.md 6.9). One owner for both roles:
/// - the **new device** asks (K4), shows the number once her other device joined, opens the envelope and keeps the
///   seed only if it is hers (security checklist 7); or takes her recovery key (K14); or starts with a new key (K23);
/// - **her device** shows the request (K7), joins only when she opened it, checks the reveal against the commitment it
///   kept, and after a fresh Face ID seals the seed to that request (K8-K10), or refuses it ("It's not me");
/// - her **device list** (K16-K19) and the account's seed fingerprint (D346).
///
/// Removal (`DEVICE_REMOVED`, a refused request) is never handled here beyond calling `onRemovedHere`: the root drops
/// this iPhone's local copy and signs out, and nothing on that path deletes an item or the synced seed (checklist 1).
///
/// Its state has no `private(set)` only because its extensions in other files set it; nothing outside them does.
@MainActor
@Observable
final class DeviceApprovalService {
    // MARK: - New device (N)

    enum AskPhase: Equatable {
        case idle
        case starting
        /// K4 before her other device opened the request: no number yet.
        case waitingForJoin(expiresAt: Date)
        /// K4 with the number to compare.
        case comparing(number: String, expiresAt: Date)
        /// K5: the key arrived and opened her records.
        case approved(byModel: String?)
        /// K20: the 10 minutes passed; the number is shown struck when it was known.
        case expired(number: String?)
        case rateLimited(retryAfterSeconds: Int?)
        /// The server could not be reached; the screen offers Try again.
        case failed
        /// The key that arrived is not hers (fingerprint or records): K22's honest screen follows.
        case notHers
    }

    var askPhase: AskPhase = .idle
    /// Her other devices, for K4's "Open Bello Hub on your …".
    var otherDevices: [AccountDevice] = []

    // MARK: - Her device (O)

    enum ApprovalStep: Equatable {
        /// Opened from the app (not a tapped notice): nothing joined until she asks for the number.
        case review
        /// "Getting the number…": joined, waiting for the new device to reveal.
        case joining
        case comparing(number: String)
        case approving
        /// K9.
        case approved
        /// K10.
        case refused
        /// Another of her devices joined first; she can still refuse.
        case answeredElsewhere
        case expired
        /// The reveal did not match the commitment kept at the join: refused for her (D348).
        case checkFailed
        /// This iPhone has no passcode, so nothing can confirm it is her (SEC-28): approving is not offered.
        case cannotApprove
        case failed
    }

    /// The request on the sheet (K7); nil when none is open.
    var incoming: KeyRequest?
    var step: ApprovalStep = .review

    // MARK: - Devices

    var devices: [AccountDevice] = []
    var isLoadingDevices = false
    var devicesFailed = false
    var thisDeviceID: String?
    /// D346: this iPhone's key is not the account's. Nothing seals or publishes until hers arrives.
    var seedMismatch = false

    /// The root drops this iPhone's local copy and signs out (D345, checklist 1). `refused`: it was "It's not me".
    @ObservationIgnored var onRemovedHere: ((_ refused: Bool) -> Void)?
    /// The key is in the Keychain and opens her records: the lock opens the app.
    @ObservationIgnored var onKeyArrived: (() async -> Void)?

    @ObservationIgnored let repository: any DeviceApprovalRepository
    @ObservationIgnored let secrets: any DeviceSecretStoring
    @ObservationIgnored let keys: KeyManager
    @ObservationIgnored let keyCheck: (any VaultKeyChecking)?
    @ObservationIgnored let authenticator: any ApprovalAuthenticating
    @ObservationIgnored let randomBytes: @Sendable (Int) -> Data
    @ObservationIgnored let makeKeyPair: @Sendable () -> Curve25519.KeyAgreement.PrivateKey
    @ObservationIgnored let now: @Sendable () -> Date
    @ObservationIgnored let defaults: UserDefaults
    /// This device's Apple model identifier (D345), sent with its request.
    @ObservationIgnored let model: String
    /// How long both sides wait between two reads of the request (`KeyRequestTiming.pollInterval` in the app). Tests
    /// pass a few milliseconds, so an exchange runs as fast as the main actor allows instead of in 2-second steps.
    @ObservationIgnored let pollInterval: Duration
    @ObservationIgnored var userID: String?
    @ObservationIgnored var askTask: Task<Void, Never>?
    @ObservationIgnored var revealTask: Task<Void, Never>?
    @ObservationIgnored var removalObserver: Task<Void, Never>?
    /// The new device's secrets for the open request: memory only, never the Keychain (checklist 2).
    @ObservationIgnored var asking: AskingRequest?
    /// The fingerprint of a Keychain seed already found not to open her records, so K4 does not check it again.
    @ObservationIgnored var rejectedKeychainSeed: String?

    struct AskingRequest {
        let requestId: String
        let privateKey: Curve25519.KeyAgreement.PrivateKey
        let nonce: Data
        let commitment: Data
        var expiresAt: Date
        var revealed = false
        var number: String?
    }

    init(
        repository: any DeviceApprovalRepository,
        secrets: any DeviceSecretStoring = KeychainDeviceSecretStore(),
        keys: KeyManager,
        keyCheck: (any VaultKeyChecking)? = nil,
        authenticator: any ApprovalAuthenticating = LocalApprovalAuthenticator(),
        randomBytes: @escaping @Sendable (Int) -> Data = DeviceApprovalService.secureRandom,
        makeKeyPair: @escaping @Sendable () -> Curve25519.KeyAgreement.PrivateKey = { .init() },
        model: String = DeviceModelIdentifier.current,
        defaults: UserDefaults = .standard,
        pollInterval: Duration = KeyRequestTiming.pollInterval,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.repository = repository
        self.secrets = secrets
        self.keys = keys
        self.keyCheck = keyCheck
        self.authenticator = authenticator
        self.randomBytes = randomBytes
        self.makeKeyPair = makeKeyPair
        self.model = model
        self.defaults = defaults
        self.pollInterval = pollInterval
        self.now = now
        thisDeviceID = try? secrets.deviceID()
        removalObserver = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .deviceRemovedHere) {
                self?.removedHere(refused: false)
            }
        }
    }

    // MARK: - Session

    /// Signed in (locked or not): the device list and the fingerprint need her id.
    func startListening(userId: String) {
        guard userID != userId else { return }
        userID = userId
        thisDeviceID = try? secrets.deviceID()
        purgeOldJoins()
    }

    /// Signed out: everything of hers leaves memory, the new device's request too.
    func stopListening() {
        stopAsking()
        // Signed out or deleted: no kept join outlives the session (checklist 2 and 8).
        try? secrets.savePendingJoins([])
        userID = nil
        incoming = nil
        step = .review
        devices = []
        otherDevices = []
        seedMismatch = false
        devicesFailed = false
    }

    // MARK: - Devices (K16-K19)

    /// Her devices, this one first.
    func loadDevices() async {
        guard let userID, !isLoadingDevices else { return }
        isLoadingDevices = true
        defer { isLoadingDevices = false }
        do {
            let all = try await repository.devices(uid: userID)
            devices = all.sorted { lhs, rhs in
                if lhs.deviceId == thisDeviceID { return true }
                if rhs.deviceId == thisDeviceID { return false }
                return (lhs.lastSeenAt ?? .distantPast) > (rhs.lastSeenAt ?? .distantPast)
            }
            otherDevices = devices.filter { $0.deviceId != thisDeviceID }
            devicesFailed = false
        } catch {
            devicesFailed = true
        }
    }

    /// Removes one of her other devices (K18): it is signed out, gets no more notices and drops its copy of the records
    /// when it next opens (D342). True when the server took it.
    func remove(_ device: AccountDevice) async -> Bool {
        guard device.deviceId != thisDeviceID else { return false }
        do {
            try await repository.removeDevice(deviceId: device.deviceId)
        } catch {
            if DeviceApprovalError.from(error) == .deviceRemoved { removedHere(refused: false) }
            return false
        }
        devices.removeAll { $0.deviceId == device.deviceId }
        otherDevices.removeAll { $0.deviceId == device.deviceId }
        return true
    }

    // MARK: - Seed fingerprint (D346)

    /// Whether the account already has a key (a fingerprint on the server). Nil when the server could not say.
    func accountHasKey(userID: String) async -> Bool? {
        do {
            return try await repository.seedFingerprint(uid: userID) != nil
        } catch {
            return nil
        }
    }

    /// After an unlock: the first device sets the account's fingerprint; the same again is fine (sent once per key);
    /// another one means this iPhone's key is not hers, and nothing seals or publishes until hers arrives.
    func registerSeedFingerprint() async {
        guard let userID, let fingerprint = try? keys.currentSeedFingerprint() else { return }
        let sentKey = DefaultsKey.seedFingerprintSent + "." + userID
        guard defaults.string(forKey: sentKey) != fingerprint else { return }
        do {
            try await repository.setSeedFingerprint(fingerprint, replace: false)
            defaults.set(fingerprint, forKey: sentKey)
            seedMismatch = false
        } catch {
            switch DeviceApprovalError.from(error) {
            case .seedMismatch: seedMismatch = true
            case .deviceRemoved: removedHere(refused: false)
            default: break
            }
        }
    }

    // MARK: - Removal (checklist 1)

    /// This iPhone was removed or refused: the local copy goes and the session ends, at the root.
    func removedHere(refused: Bool) {
        stopAsking()
        incoming = nil
        try? secrets.resetDeviceID()
        thisDeviceID = nil
        onRemovedHere?(refused)
    }

    // MARK: - Randomness

    nonisolated static func secureRandom(_ count: Int) -> Data {
        var bytes = [UInt8](repeating: 0, count: count)
        let status = SecRandomCopyBytes(kSecRandomDefault, count, &bytes)
        precondition(status == errSecSuccess, "the system's secure generator must answer")
        return Data(bytes)
    }
}

extension Notification.Name {
    /// The server answered `DEVICE_REMOVED` to a call outside this service (`registerDevice`): this iPhone was
    /// removed from her account (D345).
    static let deviceRemovedHere = Notification.Name("app.bellohub.deviceRemovedHere")
}
