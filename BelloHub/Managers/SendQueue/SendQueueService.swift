//
//  SendQueueService.swift
//  BelloHub
//

import Foundation
import Observation

/// The send queue's own state for the signed-in user (D176): what she did with each message (later, don't send, opened,
/// I didn't send it, send anyway), the channel she used last with each client (from the queue and from every
/// one-client send, D179), and the kinds she never sends a client.
/// Kept on this iPhone only (`UserDefaults`, per user: ids, dates and a channel; no name, no text), so nothing about
/// her clients leaves the iPhone. Created once in `RootView`; `start(userID:)` when the app is unlocked, `stop()`
/// when it locks or she signs out.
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

    /// Decisions older than this are dropped when saving, so the list never grows without end.
    static let keepDays = 60

    init(defaults: UserDefaults, now: @escaping @Sendable () -> Date = { Date() }) {
        self.defaults = defaults
        self.now = now
    }

    var decisions: [String: SendQueueDecision] { stored.decisions }
    var optOuts: Set<String> { stored.optOuts }

    // MARK: - Session

    func start(userID: String) {
        guard self.userID != userID else { return }
        self.userID = userID
        stored = defaults.data(forKey: Self.key(userID))
            .flatMap { try? JSONDecoder().decode(Stored.self, from: $0) } ?? Stored()
    }

    /// Forgets everything in memory (what is stored stays for the next unlock).
    func stop() {
        userID = nil
        stored = Stored()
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
        if channel != .share { stored.channels[clientID.uuidString] = channel }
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
        persist()
    }

    /// "Don't send this to her again": this kind never comes back for this client.
    func neverSend(_ kind: SendQueueKind, to clientID: UUID) {
        stored.optOuts.insert(SendQueuePlanner.optOutKey(clientID: clientID, kind: kind))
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
        persist()
    }

    private func persist() {
        guard let userID else { return }
        let cutoff = now().addingTimeInterval(-Double(Self.keepDays) * 86_400)
        stored.decisions = stored.decisions.filter { _, decision in
            let moments = [
                decision.snoozedUntil, decision.dismissedAt, decision.openedAt, decision.notSentAt, decision.keptAt
            ].compactMap { $0 }
            return moments.contains { $0 > cutoff }
        }
        guard let data = try? JSONEncoder().encode(stored) else { return }
        defaults.set(data, forKey: Self.key(userID))
    }

    private static func key(_ userID: String) -> String { DefaultsKey.sendQueueState + "." + userID }
}
