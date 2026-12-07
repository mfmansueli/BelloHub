//
//  FollowUpQueueService.swift
//  BelloHub
//

import Foundation
import Observation

/// The follow-up queue's own state for the signed-in user (routine-a items 5, 6 and 7): what she decided about each
/// suggestion (snoozed, dismissed, marked as sent), the visits she is closing in steps (`VisitClosing`), and the chats
/// opened lately (the vault's `MessageLog`, read so "Conversation opened" survives a relaunch) and the reaction notes
/// that still ask for a follow-up. Decisions and closings are in her vault, one value per key (`SharedValueList`,
/// D210), so a message she marked sent on one device is not suggested again on another (ids, dates and flags only,
/// sealed). `UserDefaults` keeps this device's copy, read first at unlock and moved into the vault once. Created once
/// in `RootView`; `start(userID:)` when the app is unlocked, `stop()` when it locks or she signs out.
@MainActor
@Observable
final class FollowUpQueueService {
    private(set) var decisions: [String: FollowUpDecision] = [:]
    private(set) var closings: [UUID: VisitClosing] = [:]
    private(set) var messageLogs: [MessageLog] = []
    /// Reaction notes that still ask for a follow-up (JOURNEY-14), clear part only.
    private(set) var openFollowUps: [IncidentFollowUpMark] = []
    /// The last `refresh()` could not read the chats or the notes: the queue screen says so and offers Try again,
    /// because a row could otherwise read "Ready to send" for a chat she already opened (toasts.md 4.3, C33).
    private(set) var refreshFailed = false

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let vault: VaultService
    @ObservationIgnored private let now: @Sendable () -> Date
    @ObservationIgnored private var userID: String?
    @ObservationIgnored private let decisionList: SharedValueList<FollowUpDecision>
    @ObservationIgnored private let closingList: SharedValueList<VisitClosing>

    /// How far back the chats opened are read.
    static let logWindowDays = 120

    init(defaults: UserDefaults, vault: VaultService, now: @escaping @Sendable () -> Date = { Date() }) {
        self.defaults = defaults
        self.vault = vault
        self.now = now
        decisionList = SharedValueList(namespace: "followUp.decision", vault: vault, now: now)
        closingList = SharedValueList(namespace: "followUp.closing", vault: vault, now: now)
    }

    // MARK: - Session

    func start(userID: String) {
        guard self.userID != userID else { return }
        self.userID = userID
        decisions = load([String: FollowUpDecision].self, key: Self.decisionsKey(userID)) ?? [:]
        let stored = load([VisitClosing].self, key: Self.closingsKey(userID)) ?? []
        closings = Dictionary(stored.map { ($0.id, $0) }, uniquingKeysWith: { _, last in last })
        decisionList.start(migrating: decisions) { [weak self] in self?.adoptDecisions($0) }
        let local = Dictionary(closings.map { ($0.key.uuidString, $0.value) }) { first, _ in first }
        closingList.start(migrating: local) { [weak self] in self?.adoptClosings($0) }
        Task { await refresh() }
    }

    /// Waits until what she did here is in the vault (tests).
    func settle() async {
        await decisionList.settle()
        await closingList.settle()
    }

    /// Forgets everything in memory (what is stored stays for the next unlock).
    func stop() {
        userID = nil
        decisions = [:]
        closings = [:]
        messageLogs = []
        openFollowUps = []
        refreshFailed = false
        decisionList.stop()
        closingList.stop()
    }

    /// Reads again what the vault holds for the queue: the chats opened in the last months and the notes that still
    /// ask for a follow-up (after a sheet closes, a pull to refresh). A failed read keeps what was there and sets
    /// `refreshFailed` until a later read succeeds.
    func refresh() async {
        guard let repository = vault.repository else { return }
        let since = now().addingTimeInterval(-Double(Self.logWindowDays) * 86_400)
        var failed = false
        do { messageLogs = try await repository.messageLogs(since: since) } catch { failed = true }
        do { openFollowUps = try await repository.openFollowUps() } catch { failed = true }
        refreshFailed = failed
    }

    // MARK: - Decisions

    /// "Later": out of the list for a week.
    func snooze(_ occurrence: String) {
        update(occurrence) {
            $0.snoozedUntil = now().addingTimeInterval(Double(FollowUpDecision.snoozeDays) * 86_400)
        }
    }

    func dismiss(_ occurrence: String) {
        update(occurrence) { $0.dismissedAt = now() }
    }

    /// She says she sent the message herself; the suggestion rests for two weeks.
    func markSent(_ occurrence: String) {
        let moment = now()
        update(occurrence) {
            $0.markedSentAt = moment
            $0.snoozedUntil = moment.addingTimeInterval(Double(FollowUpDecision.afterSentDays) * 86_400)
        }
    }

    /// Back into the list.
    func restore(_ occurrence: String) {
        decisions[occurrence] = nil
        decisionList.set([occurrence: nil])
        persistDecisions()
    }

    // MARK: - Visit closing

    func closing(for recordID: UUID) -> VisitClosing? {
        closings[recordID]
    }

    func save(_ closing: VisitClosing) {
        closings[closing.id] = closing
        closingList.set([closing.id.uuidString: closing])
        persistClosings()
    }

    /// She finished (or chose to finish) closing the visit: it leaves the queue. False when this iPhone has no
    /// closing for that visit (nothing changed), so the screen can say so instead of doing nothing.
    @discardableResult
    func complete(recordID: UUID) -> Bool {
        guard var closing = closings[recordID] else { return false }
        closing.settled = Set(VisitClosing.Step.allCases)
        closing.isDeferred = false
        closings[recordID] = closing
        closingList.set([recordID.uuidString: closing])
        persistClosings()
        return true
    }

    // MARK: - Private

    private func update(_ occurrence: String, _ change: (inout FollowUpDecision) -> Void) {
        var decision = decisions[occurrence] ?? FollowUpDecision()
        change(&decision)
        decisions[occurrence] = decision
        decisionList.set([occurrence: decision])
        persistDecisions()
    }

    /// What the vault holds now, her other devices' changes included, in place of this device's copy.
    private func adoptDecisions(_ stored: [String: FollowUpDecision]) {
        guard userID != nil, decisions != stored else { return }
        decisions = stored
        persistDecisions()
    }

    private func adoptClosings(_ stored: [String: VisitClosing]) {
        guard userID != nil else { return }
        let adopted = Dictionary(stored.values.map { ($0.id, $0) }) { first, _ in first }
        guard adopted != closings else { return }
        closings = adopted
        persistClosings()
    }

    private func persistDecisions() {
        guard let userID else { return }
        store(decisions, key: Self.decisionsKey(userID))
    }

    /// Finished closings older than a month are dropped, so the list never grows without end.
    private func persistClosings() {
        guard let userID else { return }
        let cutoff = now().addingTimeInterval(-30 * 86_400)
        let kept = closings.values.filter { !$0.isComplete || $0.recordCreatedAt > cutoff }
        closingList.forget(closings.values.filter { $0.isComplete && $0.recordCreatedAt <= cutoff }
            .map(\.id.uuidString))
        store(kept.sorted { $0.recordCreatedAt < $1.recordCreatedAt }, key: Self.closingsKey(userID))
    }

    private func load<Value: Decodable>(_ type: Value.Type, key: String) -> Value? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(type, from: $0) }
    }

    private func store(_ value: some Encodable, key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        defaults.set(data, forKey: key)
    }

    private static func decisionsKey(_ userID: String) -> String { DefaultsKey.followUpDecisions + "." + userID }
    private static func closingsKey(_ userID: String) -> String { DefaultsKey.visitClosings + "." + userID }
}
