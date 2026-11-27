//
//  FollowUpsViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the follow-up queue (2.7, routine-a items 5, 6 and 12). The data is the shared digest and the
/// queue's own state (`FollowUpQueueService`); this class builds the queue at the moment the screen asks, holds the
/// filter, and records what she decides: snooze, dismiss, bring back, and "I sent it" (her own statement, never
/// presented as proof of delivery). Each decision answers with a toast (toasts.md 2.4, C27 to C32): the row leaves the
/// screen, so the toast says where it went, with Undo where the queue can put it back (`restore`).
@MainActor
@Observable
final class FollowUpsViewModel {
    let settings: CalendarSettings
    var filter: FollowUpFilter
    var showsSetAside = false

    private let source: AgendaDigestSource
    private let queueSource: FollowUpQueueSource
    private let appointments: AppointmentService
    private let inbox: BookingSyncService?
    private let toasts: ToastService?
    private let now: @Sendable () -> Date

    init(
        settings: CalendarSettings, digest: AgendaDigestService, bookingSetup: BookingSetupService,
        queue: FollowUpQueueService, appointments: AppointmentService, inbox: BookingSyncService? = nil,
        filter: FollowUpFilter = .all, prefs: any NotificationPrefsStoring = DefaultsNotificationPrefsStore(),
        toasts: ToastService? = nil, now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.settings = settings
        self.filter = filter
        self.appointments = appointments
        self.inbox = inbox
        self.toasts = toasts
        self.now = now
        source = AgendaDigestSource(service: digest, bookingSetup: bookingSetup, settings: settings, prefs: prefs)
        queueSource = FollowUpQueueSource(digest: source, queue: queue)
    }

    // MARK: - Reading

    func queue(now: Date) -> FollowUpQueue {
        queueSource.make(now: now)
    }

    func phase(now: Date) -> ScreenPhase {
        source.phase(isEmpty: queue(now: now).isEmpty)
    }

    /// The chats opened or the notes could not be read: a row may say "Ready to send" for a chat she already opened.
    var refreshFailed: Bool { queueSource.queue.refreshFailed }

    /// Booking and reschedule requests waiting for her answer: shown apart, with the way to Alerts.
    func requestCount(now: Date) -> Int {
        guard let inbox else { return 0 }
        let alerts = InboxAlerts.make(
            snapshot: inbox.snapshot, answering: inbox.answering, timeZone: settings.timeZone, now: now
        )
        return alerts.bookingRequests.count + alerts.reschedules.count
    }

    /// The one request waiting, when there is exactly one, so the line opens it here (FT-11, as Home does); nil sends
    /// the line to Alerts.
    func requestRoute(now: Date) -> AgendaRoute? {
        guard let inbox else { return nil }
        return InboxAlerts.make(
            snapshot: inbox.snapshot, answering: inbox.answering, timeZone: settings.timeZone, now: now
        ).singleRequestRoute
    }

    // MARK: - Loading

    func start() {
        source.service.startListening()
        // The queue's notes and chats may have changed elsewhere (a note's "Follow up" turned off, JOURNEY-14).
        Task { await queueSource.queue.refresh() }
    }

    func retry() {
        Task { await refreshAsync() }
    }

    func refreshAsync() async {
        await source.service.refresh()
        await queueSource.queue.refresh()
    }

    /// A chat was opened from one of the sheets, or a note closed: read the log and the notes again, so the row says
    /// "Conversation opened" and a follow-up turned off leaves.
    func chatsChanged() {
        Task { await queueSource.queue.refresh() }
    }

    // MARK: - Decisions

    /// She says she sent it. A reminder keeps it on the visit (`reminderMarkedSentAt`); any other message in the
    /// queue's own decisions, which Undo puts back. The toast comes only after the mark is kept, never before (the
    /// old seal played before a reminder's save, C27).
    func markSent(_ item: FollowUpItem) {
        guard item.kind == .reminder else { return markOtherSent(item) }
        Task { await markSentAsync(item) }
    }

    func markSentAsync(_ item: FollowUpItem) async {
        guard item.kind == .reminder else { return markOtherSent(item) }
        // A reminder has no unmark: no Undo. Repeating the mark is safe, so a failure offers Try again.
        do {
            guard let id = item.appointmentID else { throw VaultRepositoryError.unavailable }
            try await appointments.markReminderSentByHer(id: id, now: now())
            toasts?.show(Self.text(.markedSent))
        } catch {
            toasts?.show(Self.text(.saveFailed), kind: .problem, action: ToastAction(.tryAgain) { [weak self] in
                self?.markSent(item)
            })
        }
    }

    private func markOtherSent(_ item: FollowUpItem) {
        queueSource.queue.markSent(item.occurrence)
        toasts?.show(Self.text(.markedSent), action: undo(item))
    }

    /// "Later": out of the list for a week; Undo, or "Bring back" in Set aside, returns it.
    func snooze(_ item: FollowUpItem) {
        guard item.kind.canBeSetAside else { return }
        queueSource.queue.snooze(item.occurrence)
        toasts?.show(Self.text(.setAside), action: undo(item))
    }

    func dismiss(_ item: FollowUpItem) {
        guard item.kind.canBeSetAside else { return }
        queueSource.queue.dismiss(item.occurrence)
        toasts?.show(Self.text(.removed), action: undo(item))
    }

    /// "Bring back": the row comes back where she is looking, so the toast is only said to VoiceOver.
    func restore(_ item: FollowUpItem) {
        queueSource.queue.restore(item.occurrence)
    }

    /// "Mark as done" on a visit left with Finish later: it leaves the queue (nothing about the record changes). No
    /// Undo: the queue has no way to reopen a closing.
    func finishClosing(_ item: FollowUpItem) {
        guard let recordID = item.recordID, queueSource.queue.complete(recordID: recordID) else {
            toasts?.show(Self.text(.doneFailed), kind: .problem)
            return
        }
        toasts?.show(Self.text(.markedDone))
    }

    // MARK: - Toasts

    /// What each decision's toast says (toasts.md 2.4). Never the client's name (D76).
    enum Message: CaseIterable {
        case markedSent, saveFailed, setAside, removed, markedDone, doneFailed, undone
    }

    static func text(_ message: Message) -> String {
        switch message {
        case .markedSent:
            String(interface: LocalizedStringResource("toast.followUps.markedSent", defaultValue: "Marked as sent"))
        case .saveFailed:
            String(interface: LocalizedStringResource(
                "toast.followUps.saveFailed", defaultValue: "Couldn't mark it as sent"
            ))
        case .setAside:
            String(interface: LocalizedStringResource("toast.followUps.setAside", defaultValue: "Set aside for a week"))
        case .removed:
            String(interface: LocalizedStringResource(
                "toast.followUps.removed", defaultValue: "Removed from the list"
            ))
        case .markedDone:
            String(interface: LocalizedStringResource("toast.followUps.markedDone", defaultValue: "Marked as done"))
        case .doneFailed:
            String(interface: LocalizedStringResource(
                "toast.followUps.doneFailed", defaultValue: "Couldn't mark it as done"
            ))
        case .undone:
            String(interface: LocalizedStringResource("toast.followUps.undone", defaultValue: "Back in the list"))
        }
    }

    /// Undo puts the suggestion back (the same as "Bring back"), and says so to VoiceOver: the row is back in view.
    /// It holds the shared queue, not this model, so it still works if she left the screen before tapping it.
    private func undo(_ item: FollowUpItem) -> ToastAction {
        let queue = queueSource.queue
        let toasts = toasts
        return ToastAction(.undo) {
            queue.restore(item.occurrence)
            toasts?.announce(Self.text(.undone), haptic: true)
        }
    }
}
