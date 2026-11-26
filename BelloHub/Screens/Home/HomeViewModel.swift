//
//  HomeViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of Home (2.1). The data is `AgendaDigestService`'s and the follow-up queue's (one observation
/// shared with Alerts and the queue); this class starts them, reads her hours, and turns the raw data into the day at
/// the moment the screen asks, so "in 1 h 20 min" stays true as the minutes pass (routine-a item 4: next visit, today's
/// pending items and the agenda first; one secondary card for everyone to reach out to).
@MainActor
@Observable
final class HomeViewModel {
    let settings: CalendarSettings
    private let source: AgendaDigestSource
    private let queueSource: FollowUpQueueSource
    private let bookingSetup: BookingSetupService
    /// Booking requests from the server; nil in tests that only check the local part.
    private let inbox: BookingSyncService?
    private let permissions: PermissionService?
    private let notifications: NotificationService?
    /// Her booking page; nil in tests that only check the agenda part.
    private let publishing: PublishingService?
    /// Her clients' messages, synced with the inbox on pull to refresh (HOME-09); nil in tests of the local part.
    private let mailbox: MailboxService?
    /// The free-registration count and the plan, for the card once 3 or fewer are left (FT-12); nil in tests of the
    /// agenda part.
    private let registration: ClientRegistrationService?
    private let subscription: (any SubscriptionStatusProviding)?
    private let nudges: any RegistrationNudgeStoring
    /// When she put the registration card away, per count left.
    private(set) var nudgeDismissals: [RegistrationNudge.Dismissal]

    init(
        settings: CalendarSettings, digest: AgendaDigestService, bookingSetup: BookingSetupService,
        queue: FollowUpQueueService, inbox: BookingSyncService? = nil, permissions: PermissionService? = nil,
        notifications: NotificationService? = nil, publishing: PublishingService? = nil,
        mailbox: MailboxService? = nil, registration: ClientRegistrationService? = nil,
        subscription: (any SubscriptionStatusProviding)? = nil,
        nudges: any RegistrationNudgeStoring = DefaultsRegistrationNudgeStore(),
        prefs: any NotificationPrefsStoring = DefaultsNotificationPrefsStore()
    ) {
        self.registration = registration
        self.subscription = subscription
        self.nudges = nudges
        nudgeDismissals = nudges.load()
        self.settings = settings
        self.bookingSetup = bookingSetup
        self.inbox = inbox
        self.permissions = permissions
        self.notifications = notifications
        self.publishing = publishing
        self.mailbox = mailbox
        source = AgendaDigestSource(service: digest, bookingSetup: bookingSetup, settings: settings, prefs: prefs)
        queueSource = FollowUpQueueSource(digest: source, queue: queue)
    }

    // MARK: - Reading

    func digest(now: Date) -> AgendaDigest {
        source.digest(now: now)
    }

    func pending(digest: AgendaDigest, now: Date) -> HomePending {
        let requests = inboxAlerts(now: now)
        return HomePending.make(
            queue: queueSource.make(now: now),
            requestCount: (requests?.bookingRequests.count ?? 0) + (requests?.reschedules.count ?? 0),
            notificationsUndecided: permissions?.status(of: .notifications) == .notDetermined,
            hasUpcomingVisit: digest.nextVisit != nil, isPageLive: publishing?.state.isLive ?? false,
            waitlistCount: requests?.canTakeOpenTime ?? 0
        )
    }

    /// HOME-09: the one request waiting, when there is exactly one; nil sends "Booking requests" to Alerts.
    func requestRoute(now: Date) -> AgendaRoute? {
        inboxAlerts(now: now)?.singleRequestRoute
    }

    private func inboxAlerts(now: Date) -> InboxAlerts? {
        inbox.map {
            InboxAlerts.make(snapshot: $0.snapshot, answering: $0.answering, timeZone: settings.timeZone, now: now)
        }
    }

    /// Her page is not online yet: Home leads with the card that puts it online (HOME-01).
    var showsPageOffer: Bool {
        publishing.map { HomePageOffer.shows($0.state) } ?? false
    }

    /// The free-registration card (`RegistrationNudge.homeCard`), or nil: with a plan, before the plan is known, with
    /// more than 3 free registrations left, or put away for this count.
    func registrationCard(now: Date) -> RegistrationNudge.Card? {
        guard let registration, let subscription else { return nil }
        return RegistrationNudge.homeCard(
            registration.usage, planKnown: subscription.knowsPlan, dismissals: nudgeDismissals, now: now
        )
    }

    /// How many registrations are free, for the card's "You've used your 10 free registrations".
    var registrationLimit: Int { registration?.usage.limit ?? RegistrationQuota.freeLimit }

    /// Records still owed: completed bookings with nothing written, and drafts (`RecordPending`).
    func records(now: Date) -> RecordPending {
        source.records(now: now)
    }

    /// Past visits still booked (`VisitsToClose`): the same list as Alerts'.
    func toClose(now: Date) -> [Appointment] {
        source.toClose(now: now)
    }

    var clientNames: [UUID: String] { source.clientNames }

    func reachOut(now: Date) -> HomeReachOut {
        HomeReachOut.make(queue: queueSource.make(now: now))
    }

    /// Loading until the visits arrived once, an error when the vault is not available, otherwise content (an empty day
    /// is a state of the content, because the queue below may still have something to say).
    var phase: ScreenPhase {
        source.phase(isEmpty: false)
    }

    // MARK: - Actions

    /// Starts the observation and reads her hours (for the open slots of the week).
    func start() {
        source.service.startListening()
        // The queue's notes and chats may have changed on another tab (a note's "Follow up" turned off, JOURNEY-14).
        Task { await queueSource.queue.refresh() }
        Task { await loadHours() }
        Task { await permissions?.refresh() }
    }

    func retry() {
        Task { await refreshAsync() }
    }

    /// Pull to refresh reads everything Home shows: her calendar, the message logs, and the server's requests and
    /// her clients' messages (HOME-09), side by side.
    func refreshAsync() async {
        async let calendar: Void = source.service.refresh()
        async let logs: Void = queueSource.queue.refresh()
        async let requests: Void = syncServer()
        _ = await (calendar, logs, requests)
        await loadHours()
    }

    private func syncServer() async {
        await inbox?.syncAsync()
        await mailbox?.syncAsync()
    }

    /// The system dialog, asked now that a visit is coming or her page is online; when she agrees, the visit reminders
    /// are scheduled at once.
    /// "Not now" on the registration card: away until fewer are left (or, once all are used, for a while).
    func dismissRegistrationCard(_ card: RegistrationNudge.Card, now: Date) {
        nudgeDismissals = RegistrationNudge.dismissing(card, in: nudgeDismissals, now: now)
        nudges.save(nudgeDismissals)
    }

    func turnOnNotifications() {
        Task {
            guard await permissions?.request(.notifications) == .granted else { return }
            await notifications?.reschedule()
        }
    }

    // MARK: - Private

    private func loadHours() async {
        try? await bookingSetup.load(timeZoneID: settings.timeZoneID)
    }
}
