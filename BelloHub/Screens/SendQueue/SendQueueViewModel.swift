//
//  SendQueueViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of "See all" (D176): the whole send queue worked out at the moment the screen asks (now, later
/// today, the next days, done today, left behind today), and the two decisions made here: "I didn't send it", which
/// puts a message back, and "Send anyway" for one that passed its time.
@MainActor
@Observable
final class SendQueueViewModel {
    let settings: CalendarSettings
    private let source: SendQueueSource
    private let regionChannel: MessagingChannel
    private let toasts: ToastService?

    init(
        settings: CalendarSettings, digest: AgendaDigestService, bookingSetup: BookingSetupService,
        followUps: FollowUpQueueService, queue: SendQueueService,
        prefs: any NotificationPrefsStoring = InMemoryNotificationPrefsStore(),
        regionChannel: MessagingChannel = .whatsapp, toasts: ToastService? = nil, formLinks: FormLinkService? = nil
    ) {
        self.settings = settings
        self.regionChannel = regionChannel
        self.toasts = toasts
        let digestSource = AgendaDigestSource(
            service: digest, bookingSetup: bookingSetup, settings: settings, prefs: prefs
        )
        source = SendQueueSource(digest: digestSource, followUps: followUps, queue: queue, formLinks: formLinks)
    }

    // MARK: - Reading

    func queue(now: Date) -> SendQueue {
        source.make(now: now)
    }

    func phase(now: Date) -> ScreenPhase {
        source.digest.phase(isEmpty: queue(now: now).isEmpty)
    }

    func channel(for item: SendQueueItem) -> MessagingChannel {
        ClientSendPlan.channel(remembered: source.queue.channel(for: item.client.id), region: regionChannel)
    }

    /// The coming days' messages by day, in order.
    func upcomingDays(_ queue: SendQueue) -> [(day: Date, items: [SendQueueItem])] {
        let calendar = source.calendar
        let byDay = Dictionary(grouping: queue.upcoming) { calendar.startOfDay(for: $0.due) }
        return byDay.keys.sorted().map { (day: $0, items: byDay[$0] ?? []) }
    }

    // MARK: - Actions

    func start() {
        source.digest.service.startListening()
        Task { await source.followUps.refresh() }
    }

    func refreshAsync() async {
        await source.digest.service.refresh()
        await source.followUps.refresh()
    }

    /// "I didn't send it": the message is back in the queue.
    func notSent(_ item: SendQueueItem) {
        source.queue.markNotSent(item.occurrences)
        toasts?.show(String(interface: LocalizedStringResource(
            "sendQueue.toast.backInQueue", defaultValue: "Back in the list"
        )))
    }

    /// "Send anyway": sendable again today; the sheet opens on it.
    func sendAnyway(_ item: SendQueueItem) -> SendQueueRun {
        source.queue.keep(item.occurrences)
        return SendQueueRun(items: [item])
    }
}
