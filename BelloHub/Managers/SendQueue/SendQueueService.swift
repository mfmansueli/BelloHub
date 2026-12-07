//
//  SendQueueService.swift
//  BelloHub
//

import Foundation
import Observation

/// The send queue's own state for the signed-in user (D176): what she did with each message (later, don't send, opened,
/// I didn't send it, send anyway), the channel she used last with each client (from the queue and from every
/// one-client send, D179), and the kinds she never sends a client.
/// Kept in her vault, one value per key (`SharedValueList`, D210), so a message she sent or put off on one device is
/// sent or put off on all of them and no client gets it twice; ids, dates and a channel only, sealed, never on the
/// server. `UserDefaults` keeps this device's copy, read first at unlock and moved into the vault once.
/// Created once in `RootView`; `start(userID:)` when the app is unlocked, `stop()` when it locks or she signs out.
@MainActor
@Observable
final class SendQueueService {
    /// What is stored, as one JSON value.
    struct Stored: Codable, Equatable, Sendable {
        var decisions: [String: SendQueueDecision] = [:]
        /// The channel she used last with a client, by the client's id.
        var channels: [String: MessageChannel] = [:]
        /// `SendQueuePlanner.optOutKey` pairs.
        var optOuts: Set<String> = []
    }

    private(set) var stored = Stored()

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let now: @Sendable () -> Date
    @ObservationIgnored private var userID: String?
    @ObservationIgnored private let decisionList: SharedValueList<SendQueueDecision>?
    @ObservationIgnored private let channelList: SharedValueList<MessageChannel>?
    @ObservationIgnored private let optOutList: SharedValueList<Bool>?

    /// Decisions older than this are dropped when saving, so the list never grows without end.
    static let keepDays = 60

    init(defaults: UserDefaults, vault: VaultService? = nil, now: @escaping @Sendable () -> Date = { Date() }) {
        self.defaults = defaults
        self.now = now
        decisionList = vault.map { SharedValueList(namespace: "sendQueue.decision", vault: $0, now: now) }
        channelList = vault.map { SharedValueList(namespace: "sendQueue.channel", vault: $0, now: now) }
        optOutList = vault.map { SharedValueList(namespace: "sendQueue.optOut", vault: $0, now: now) }
    }

    var decisions: [String: SendQueueDecision] { stored.decisions }
    var optOuts: Set<String> { stored.optOuts }

    // MARK: - Session

    func start(userID: String) {
        guard self.userID != userID else { return }
        self.userID = userID
        stored = defaults.data(forKey: Self.key(userID))
            .flatMap { try? JSONDecoder().decode(Stored.self, from: $0) } ?? Stored()
        decisionList?.start(migrating: stored.decisions) { [weak self] in self?.adopt(\.decisions, $0) }
        channelList?.start(migrating: stored.channels) { [weak self] in self?.adopt(\.channels, $0) }
        let optOuts = Dictionary(stored.optOuts.map { ($0, true) }) { first, _ in first }
        optOutList?.start(migrating: optOuts) { [weak self] in self?.adopt(\.optOuts, Set($0.keys)) }
    }

    /// Reads her decisions again from the vault (Alerts' pull to refresh; iCloud's import already does it by itself).
    func reload() async {
        await decisionList?.reload()
        await channelList?.reload()
        await optOutList?.reload()
    }

    /// Waits until what she did here is in the vault (tests).
    func settle() async {
        await decisionList?.settle()
        await channelList?.settle()
        await optOutList?.settle()
    }

    /// Forgets everything in memory (what is stored stays for the next unlock).
    func stop() {
        userID = nil
        stored = Stored()
        decisionList?.stop()
        channelList?.stop()
        optOutList?.stop()
    }

    // MARK: - Decisions

    /// "Later": every message of the item waits until `until`.
    func snooze(_ occurrences: [String], until: Date) {
        update(occurrences) { $0.snoozedUntil = until }
    }

    /// "Don't send": the item leaves the queue.
    func dismiss(_ occurrences: [String]) {
        update(occurrences) { $0.dismissedAt = self.now() }
    }

    /// The chat opened from the queue: the item is done for today, and the channel is remembered for this client.
    func markOpened(_ occurrences: [String], clientID: UUID, channel: MessageChannel) {
        let moment = now()
        update(occurrences) {
            $0.openedAt = moment
            $0.snoozedUntil = nil
        }
        remember(channel, for: clientID)
    }

    /// The chat app she just used with this client, from the queue or from any one-client send (D179), so the next
    /// message to her opens the same app first. A share says nothing about her habit and is not kept.
    func remember(_ channel: MessageChannel, for clientID: UUID) {
        guard channel != .share else { return }
        stored.channels[clientID.uuidString] = channel
        channelList?.set([clientID.uuidString: channel])
        persist()
    }

    /// "I didn't send it": the item is back in the queue, whatever chat was opened before.
    func markNotSent(_ occurrences: [String]) {
        let moment = now()
        update(occurrences) {
            $0.openedAt = nil
            $0.notSentAt = moment
        }
    }

    /// "Send anyway" on a message left behind: sendable again for the rest of today.
    func keep(_ occurrences: [String]) {
        update(occurrences) {
            $0.keptAt = self.now()
            $0.dismissedAt = nil
        }
    }

    /// Undo of a decision: the messages are as they were before it.
    func restore(_ occurrences: [String], to previous: [String: SendQueueDecision]) {
        for occurrence in occurrences { stored.decisions[occurrence] = previous[occurrence] }
        decisionList?.set(Dictionary(occurrences.map { ($0, previous[$0]) }) { first, _ in first })
        persist()
    }

    /// "Don't send this to her again": this kind never comes back for this client.
    func neverSend(_ kind: SendQueueKind, to clientID: UUID) {
        let key = SendQueuePlanner.optOutKey(clientID: clientID, kind: kind)
        stored.optOuts.insert(key)
        optOutList?.set([key: true])
        persist()
    }

    /// The channel she used last with this client; nil when she never sent one from the queue.
    func channel(for clientID: UUID) -> MessageChannel? {
        stored.channels[clientID.uuidString]
    }

    // MARK: - Private

    private func update(_ occurrences: [String], _ change: (inout SendQueueDecision) -> Void) {
        for occurrence in occurrences {
            var decision = stored.decisions[occurrence] ?? SendQueueDecision()
            change(&decision)
            stored.decisions[occurrence] = decision
        }
        decisionList?.set(Dictionary(occurrences.map { ($0, stored.decisions[$0]) }) { first, _ in first })
        persist()
    }

    /// What the vault holds now, her other devices' changes included, in place of this device's copy.
    private func adopt<Field: Equatable>(_ field: WritableKeyPath<Stored, Field>, _ value: Field) {
        guard userID != nil, stored[keyPath: field] != value else { return }
        stored[keyPath: field] = value
        persist()
    }

    private func persist() {
        guard let userID else { return }
        let cutoff = now().addingTimeInterval(-Double(Self.keepDays) * 86_400)
        let kept = stored.decisions.filter { _, decision in
            let moments = [
                decision.snoozedUntil, decision.dismissedAt, decision.openedAt, decision.notSentAt, decision.keptAt
            ].compactMap { $0 }
            return moments.contains { $0 > cutoff }
        }
        decisionList?.forget(stored.decisions.keys.filter { kept[$0] == nil })
        stored.decisions = kept
        guard let data = try? JSONEncoder().encode(stored) else { return }
        defaults.set(data, forKey: Self.key(userID))
    }

    private static func key(_ userID: String) -> String { DefaultsKey.sendQueueState + "." + userID }
}
