//
//  FollowUpQueueService.swift
//  BelloHub
//

import Foundation
import Observation

/// The follow-up queue's own state for the signed-in user (routine-a items 5, 6 and 7): the visits she is closing in
/// steps (`VisitClosing`), the chats opened lately (the vault's `MessageLog`, read so "Conversation opened" survives
/// a relaunch) and the reaction notes that still ask for a follow-up. What she decided about each suggestion (later,
/// remove, I sent it) belongs to the send queue (D216): the same message, one decision, read and written there.
/// Closings are kept only in her vault, one value per key (`SharedValueList`, D210). Created once in `RootView`;
/// `start(userID:)` when the app is unlocked, `stop()` when it locks or she signs out.
@MainActor
@Observable
final class FollowUpQueueService {
    private(set) var closings: [UUID: VisitClosing] = [:]
    private(set) var messageLogs: [MessageLog] = []
    /// Reaction notes that still ask for a follow-up (JOURNEY-14), clear part only.
    private(set) var openFollowUps: [IncidentFollowUpMark] = []
    /// The last `refresh()` could not read the chats or the notes: the queue screen says so and offers Try again,
    /// because a row could otherwise read "Ready to send" for a chat she already opened (toasts.md 4.3, C33).
    private(set) var refreshFailed = false

    @ObservationIgnored private let vault: VaultService
    @ObservationIgnored private let sendQueue: SendQueueService
    @ObservationIgnored private let now: @Sendable () -> Date
    @ObservationIgnored private var userID: String?
    @ObservationIgnored private let closingList: SharedValueList<VisitClosing>

    /// How far back the chats opened are read.
    static let logWindowDays = 120

    init(vault: VaultService, sendQueue: SendQueueService, now: @escaping @Sendable () -> Date = { Date() }) {
        self.vault = vault
        self.sendQueue = sendQueue
        self.now = now
        closingList = SharedValueList(namespace: "followUp.closing", vault: vault, now: now)
    }

    // MARK: - Session

    func start(userID: String) {
        guard self.userID != userID else { return }
        self.userID = userID
        closings = [:]
        closingList.start { [weak self] in self?.adoptClosings($0) }
        Task { await refresh() }
    }

    /// Waits until what she did here is in the vault (tests).
    func settle() async {
        await sendQueue.settle()
        await closingList.settle()
    }

    /// Forgets everything in memory (the vault keeps it for the next unlock).
    func stop() {
        userID = nil
        closings = [:]
        messageLogs = []
        openFollowUps = []
        refreshFailed = false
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

    // MARK: - Decisions (the send queue's)

    /// Her decisions about the suggestions, by `MessageOccurrence`: the send queue's, the one owner (D216).
    var decisions: [String: SendQueueDecision] { sendQueue.decisions }

    /// "Later": out of the list for a week.
    func snooze(_ occurrence: String) {
        let until = now().addingTimeInterval(Double(SendQueueService.followUpSnoozeDays) * 86_400)
        sendQueue.snooze([occurrence], until: until)
    }

    func dismiss(_ occurrence: String) {
        sendQueue.dismiss([occurrence])
    }

    /// She says she sent the message herself; the suggestion rests for two weeks.
    func markSent(_ occurrence: String) {
        sendQueue.markSent([occurrence])
    }

    /// Back into the list.
    func restore(_ occurrence: String) {
        sendQueue.restore([occurrence], to: [:])
    }

    // MARK: - Visit closing

    func closing(for recordID: UUID) -> VisitClosing? {
        closings[recordID]
    }

    func save(_ closing: VisitClosing) {
        closings[closing.id] = closing
        closingList.set([closing.id.uuidString: closing])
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
        return true
    }

    // MARK: - Private

    /// What the vault holds now, her other devices' changes included. Finished closings older than a month are
    /// forgotten, so the list never grows without end.
    private func adoptClosings(_ stored: [String: VisitClosing]) {
        guard userID != nil else { return }
        let cutoff = now().addingTimeInterval(-30 * 86_400)
        let old = stored.values.filter { $0.isComplete && $0.recordCreatedAt <= cutoff }
        if !old.isEmpty { closingList.forget(old.map(\.id.uuidString)) }
        let kept = stored.values.filter { !($0.isComplete && $0.recordCreatedAt <= cutoff) }
        let adopted = Dictionary(kept.map { ($0.id, $0) }) { first, _ in first }
        guard adopted != closings else { return }
        closings = adopted
    }
}
