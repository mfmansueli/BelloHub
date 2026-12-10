//
//  SendQueueService.swift
//  BelloHub
//

import Foundation
import Observation

/// The send queue's own state for the signed-in user (D176): what she did with each message (later, don't send, opened,
/// I didn't send it, send anyway), the channel she used last with each client (from the queue and from every
/// one-client send, D179), and the kinds she never sends a client. The one owner of these decisions (D216): Alerts,
/// "See all", one by one, Home and the follow-up list all read them here, and they are kept only in her vault, one
/// value per key (`SharedValueList`, D210), so a message she sent or put off on one device is sent or put off on all
/// of them and no client gets it twice; ids, dates and a channel only, sealed, never on the server.
/// Created once in `RootView`; `start(userID:)` when the app is unlocked, `stop()` when it locks or she signs out.
@MainActor
@Observable
final class SendQueueService {
    /// What she decided, as the vault holds it.
    struct Stored: Equatable, Sendable {
        var decisions: [String: SendQueueDecision] = [:]
        /// The channel she used last with a client, by the client's id.
        var channels: [String: MessageChannel] = [:]
        /// `SendQueuePlanner.optOutKey` pairs.
        var optOuts: Set<String> = []
        /// P8 (D248): follow-up photos she planned, by the visit's record id.
        var photoPlans: [String: FollowUpPhotoPlan] = [:]
    }

    private(set) var stored = Stored()

    @ObservationIgnored private let now: @Sendable () -> Date
    @ObservationIgnored private var userID: String?
    @ObservationIgnored private let decisionList: SharedValueList<SendQueueDecision>
    @ObservationIgnored private let channelList: SharedValueList<MessageChannel>
    @ObservationIgnored private let optOutList: SharedValueList<Bool>
    @ObservationIgnored private let photoPlanList: SharedValueList<FollowUpPhotoPlan>

    /// Decisions older than this are forgotten, so the list never grows without end.
    static let keepDays = 60
    /// How long "Later" in the follow-up list puts a suggestion aside.
    static let followUpSnoozeDays = 7
    /// How long a suggestion rests after she said she sent it herself.
    static let afterSentDays = 14

    init(vault: VaultService, now: @escaping @Sendable () -> Date = { Date() }) {
        self.now = now
        decisionList = SharedValueList(namespace: "sendQueue.decision", vault: vault, now: now)
        channelList = SharedValueList(namespace: "sendQueue.channel", vault: vault, now: now)
        optOutList = SharedValueList(namespace: "sendQueue.optOut", vault: vault, now: now)
        photoPlanList = SharedValueList(namespace: "sendQueue.photoPlan", vault: vault, now: now)
    }

    var decisions: [String: SendQueueDecision] { stored.decisions }
    var optOuts: Set<String> { stored.optOuts }
    var photoPlans: [FollowUpPhotoPlan] { Array(stored.photoPlans.values) }

    // MARK: - Session

    func start(userID: String) {
        guard self.userID != userID else { return }
        self.userID = userID
        stored = Stored()
        decisionList.start { [weak self] in self?.adoptDecisions($0) }
        channelList.start { [weak self] in self?.adopt(\.channels, $0) }
        optOutList.start { [weak self] in self?.adopt(\.optOuts, Set($0.keys)) }
        photoPlanList.start { [weak self] in self?.adoptPhotoPlans($0) }
    }

    /// Reads her decisions again from the vault (Alerts' pull to refresh; iCloud's import already does it by itself).
    func reload() async {
        await decisionList.reload()
        await channelList.reload()
        await optOutList.reload()
        await photoPlanList.reload()
    }

    /// Waits until what she did here is in the vault (tests).
    func settle() async {
        await decisionList.settle()
        await channelList.settle()
        await optOutList.settle()
        await photoPlanList.settle()
    }

    /// Forgets everything in memory (the vault keeps it for the next unlock).
    func stop() {
        userID = nil
        stored = Stored()
        decisionList.stop()
        channelList.stop()
        optOutList.stop()
        photoPlanList.stop()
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
        channelList.set([clientID.uuidString: channel])
    }

    /// "I sent it" in the follow-up list: done, and it rests for `afterSentDays`.
    func markSent(_ occurrences: [String]) {
        let moment = now()
        update(occurrences) {
            $0.openedAt = moment
            $0.snoozedUntil = moment.addingTimeInterval(Double(Self.afterSentDays) * 86_400)
        }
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
        decisionList.set(Dictionary(occurrences.map { ($0, previous[$0]) }) { first, _ in first })
    }

    /// "Don't send this to her again": this kind never comes back for this client.
    func neverSend(_ kind: SendQueueKind, to clientID: UUID) {
        let key = SendQueuePlanner.optOutKey(clientID: clientID, kind: kind)
        stored.optOuts.insert(key)
        optOutList.set([key: true])
    }

    // MARK: - Follow-up photos (P8, F14)

    /// "Ask for follow-up photos" after a visit: on its day the request shows in "To send". Planning the same visit
    /// again moves the day.
    func planPhotos(_ plan: FollowUpPhotoPlan) {
        stored.photoPlans[plan.recordID.uuidString] = plan
        photoPlanList.set([plan.recordID.uuidString: plan])
    }

    /// The plan of this visit, if she made one.
    func photoPlan(recordID: UUID) -> FollowUpPhotoPlan? {
        stored.photoPlans[recordID.uuidString]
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
        decisionList.set(Dictionary(occurrences.map { ($0, stored.decisions[$0]) }) { first, _ in first })
    }

    /// What the vault holds now, her other devices' changes included. Decisions past `keepDays` are forgotten here.
    private func adoptDecisions(_ value: [String: SendQueueDecision]) {
        guard userID != nil else { return }
        let cutoff = now().addingTimeInterval(-Double(Self.keepDays) * 86_400)
        let expired = value.filter { _, decision in
            ![decision.snoozedUntil, decision.dismissedAt, decision.openedAt, decision.notSentAt, decision.keptAt]
                .compactMap { $0 }.contains { $0 > cutoff }
        }
        if !expired.isEmpty { decisionList.forget(Array(expired.keys)) }
        let kept = value.filter { expired[$0.key] == nil }
        if stored.decisions != kept { stored.decisions = kept }
    }

    /// Plans whose day is past `keepDays` are forgotten here, like the decisions.
    private func adoptPhotoPlans(_ value: [String: FollowUpPhotoPlan]) {
        guard userID != nil else { return }
        let cutoff = now().addingTimeInterval(-Double(Self.keepDays) * 86_400)
        let expired = value.filter { $0.value.dueDay < cutoff }
        if !expired.isEmpty { photoPlanList.forget(Array(expired.keys)) }
        let kept = value.filter { expired[$0.key] == nil }
        if stored.photoPlans != kept { stored.photoPlans = kept }
    }

    private func adopt<Field: Equatable>(_ field: WritableKeyPath<Stored, Field>, _ value: Field) {
        guard userID != nil, stored[keyPath: field] != value else { return }
        stored[keyPath: field] = value
    }
}
