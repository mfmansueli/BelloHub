//
//  NotificationService.swift
//  BelloHub
//

import Foundation
import Observation

/// Keeps the phone's pending local notifications in step with her calendar: next-visit reminders, birthdays, the daily
/// summary and "reminders ready". It watches the visits and the clients (`startListening` / `stopListening`), and after
/// every change asks `NotificationPlanner` for the plan and hands it to the scheduler, which replaces what was there.
///
/// Notifications are **generic**: no client or service name ever reaches the lock screen (docs/06 section 8), which the
/// planner guarantees by construction. Nothing is scheduled without the notification permission, asked for through
/// `PermissionService` (onboarding, or the Alerts tab). Her choices (quiet hours, which kinds) are read from
/// `NotificationPrefsStoring`; the settings screen writes them.
///
/// It reads the calendar for its own window (the coming days) instead of sharing `AgendaDigestService`'s stream,
/// because the two need different ranges and the planner must keep working while no screen is on.
@MainActor
@Observable
final class NotificationService {
    /// How many notifications the last plan scheduled, for the Alerts tab to say something true.
    private(set) var scheduledCount = 0

    private let appointments: AppointmentService
    private let vault: VaultService
    private let permissions: PermissionService
    private let profile: ProfileService
    private let prefs: any NotificationPrefsStoring
    private let scheduler: any NotificationScheduling
    private let checkIns: any CheckInReminderStoring
    private let now: @Sendable () -> Date
    private let listeners = TaskBag()
    @ObservationIgnored private var sharedCheckIns: SharedValueList<CheckInReminder>?
    private var isRescheduling = false
    private var needsAnother = false
    /// D176: when the send queue has messages due, worked out by the screens' own source (`SendQueueSource`), so the
    /// notices and Alerts never disagree. Nil (not wired, or the visits not read yet) keeps "Reminders ready".
    @ObservationIgnored var sendQueueNotices: (@MainActor (Date) -> [SendQueueNotices.Notice]?)?
    /// D216: her decisions in Alerts (`SendQueueService.decisions`), so "Reminders ready" counts what Alerts holds.
    @ObservationIgnored var messageDecisions: (@MainActor () -> [String: SendQueueDecision])?

    init(
        appointments: AppointmentService, vault: VaultService, permissions: PermissionService, profile: ProfileService,
        prefs: any NotificationPrefsStoring = InMemoryNotificationPrefsStore(),
        scheduler: any NotificationScheduling = UserNotificationScheduler(),
        checkIns: any CheckInReminderStoring = InMemoryCheckInReminderStore(),
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.checkIns = checkIns
        self.appointments = appointments
        self.vault = vault
        self.permissions = permissions
        self.profile = profile
        self.prefs = prefs
        self.scheduler = scheduler
        self.now = now
    }

    // MARK: - Listening

    /// Starts watching the calendar and the clients. Safe to call again: it restarts what runs.
    func startListening() {
        stopListening()
        guard let repository = vault.repository else { return }
        let window = DateInterval(start: now(), duration: TimeInterval(NotificationPlanner.horizonDays * 86_400))
        let visits = appointments.stream(in: window)
        let people = repository.clients()
        listeners.add([
            // The statuses are empty until read once; without this the first plan would think nothing is allowed.
            Task { [weak self] in
                await self?.permissionMayHaveChanged()
            },
            Task { [weak self] in
                for await _ in visits {
                    guard let self, !Task.isCancelled else { return }
                    await reschedule()
                }
            },
            Task { [weak self] in
                for await _ in people {
                    guard let self, !Task.isCancelled else { return }
                    await reschedule()
                }
            }
        ])
    }

    /// Stops watching. The scheduled notifications stay (a locked phone still tells her about her next visit);
    /// `removeAll()` takes them away on sign-out.
    func stopListening() {
        listeners.cancelAll()
    }

    // MARK: - Sharing

    /// Her check-in reminders are hers, not one device's (D216): her vault is their only copy, one per client, so a
    /// reminder set on one iPhone waits on all of them and one taken back is gone everywhere. An account with none in
    /// its vault starts with none, never the last account's.
    func startSharing() {
        let list = SharedValueList<CheckInReminder>(namespace: "notifications.checkIn", vault: vault, now: now)
        sharedCheckIns = list
        list.start { [weak self] values in
            guard let self else { return }
            let arrived = values.values.sorted { $0.fireAt < $1.fireAt }
            guard Set(arrived) != Set(checkIns.load()) else { return }
            checkIns.save(arrived)
            Task { await self.reschedule() }
        }
    }

    func stopSharing() {
        sharedCheckIns?.stop()
        sharedCheckIns = nil
    }

    /// Waits until her last change is in the vault (tests).
    func settleSharing() async {
        await sharedCheckIns?.settle()
    }

    // MARK: - Scheduling

    /// Rebuilds the plan from the calendar as it is now. A call while one is running asks for one more pass after it,
    /// so two quick changes never leave the older plan on the phone.
    func reschedule() async {
        if isRescheduling {
            needsAnother = true
            return
        }
        isRescheduling = true
        defer { isRescheduling = false }
        repeat {
            needsAnother = false
            await scheduleOnce()
        } while needsAnother
    }

    /// The permission may have changed in Settings while the app was away: read it again and reschedule.
    func permissionMayHaveChanged() async {
        await permissions.refresh()
        await reschedule()
    }

    /// "Remind me tomorrow": a generic nudge tomorrow morning (business time zone) to check in on this client; a tap
    /// opens the reaction note it was set for (`incidentID`), else her record. One per client, the newest wins.
    func remindToCheckIn(clientID: UUID, incidentID: UUID? = nil) async {
        let moment = now()
        let fireAt = CheckInReminder.tomorrowMorning(after: moment, calendar: businessCalendar)
        let reminder = CheckInReminder(clientID: clientID, fireAt: fireAt, incidentID: incidentID)
        let before = checkIns.load()
        checkIns.save(CheckInReminder.adding(reminder, to: before, now: moment))
        sharedCheckIns?.set([clientID.uuidString: reminder])
        // The ones that already rang need no removal: every device drops them by their time.
        let rang = before.filter { $0.fireAt <= moment && $0.clientID != clientID }
        sharedCheckIns?.forget(rang.map(\.clientID.uuidString))
        await reschedule()
    }

    /// Takes back the check-in reminder of this client (JOURNEY-14): she turned off "Follow up" on the reaction note it
    /// was set for. Nothing to do when none waits.
    func cancelCheckIn(clientID: UUID) async {
        let reminders = checkIns.load()
        guard reminders.contains(where: { $0.clientID == clientID }) else { return }
        checkIns.save(reminders.filter { $0.clientID != clientID })
        // Kept as a removal, so her other iPhone takes it back too.
        sharedCheckIns?.set([clientID.uuidString: nil])
        await reschedule()
    }

    /// A reminder for this client waits to ring.
    func hasCheckInReminder(clientID: UUID) -> Bool {
        checkIns.load().contains { $0.clientID == clientID && $0.fireAt > now() }
    }

    /// Removes every notification this app scheduled (sign-out), and this iPhone's copy of the reminders she asked for
    /// (her vault keeps them for her next sign-in).
    func removeAll() async {
        checkIns.save([])
        stopListening()
        await scheduler.removeAllScheduled()
        scheduledCount = 0
    }

    // MARK: - Private

    private static let firstDay = Date(timeIntervalSince1970: 0)

    private func scheduleOnce() async {
        guard permissions.status(of: .notifications) == .granted else {
            await scheduler.removeAllScheduled()
            scheduledCount = 0
            return
        }
        // A vault that is not open (locked, or the store failed) leaves the phone as it is: the old plan still
        // helps her.
        guard let repository = vault.repository else { return }
        let moment = now()
        let calendar = businessCalendar
        // She reads these, so they are in the interface language (not the business language of her messages).
        let locale = InterfaceLocale.current
        let window = DateInterval(start: moment, duration: TimeInterval(NotificationPlanner.horizonDays * 86_400))
        let choices = prefs.load()
        do {
            let visits = try await appointments.appointments(in: window)
            let clients = try await repository.allClients()
            let marks = try await repository.recordMarks()
            let owed = try await recordsToWrite(clients: clients, marks: marks, now: moment, calendar: calendar)
            // JOURNEY-04: today's and tomorrow's visits at any hour, so the evening nudge counts the ones still open.
            let today = calendar.startOfDay(for: moment)
            let dayVisits = try await appointments.appointments(
                in: DateInterval(start: today, duration: TimeInterval(2 * 86_400 + 3_600))
            )
            // "Follow-ups due" needs every visit ever made (each client's last one) and the services' intervals; read
            // only while the switch is on.
            let history = choices.followUpsDue
                ? try await appointments.appointments(in: DateInterval(start: Self.firstDay, end: window.end)) : []
            let services = choices.followUpsDue ? try await repository.services() : []
            let plans = choices.followUpsDue ? try await repository.allSessionPlans() : []
            let queueNotices = sendQueueNotices?(moment)
            var input = NotificationPlanner.Input(
                now: moment, calendar: calendar, appointments: visits, clients: clients, prefs: choices,
                recordsToWrite: owed, dayVisits: dayVisits, checkIns: checkIns.load(), history: history,
                services: services, recordMarks: choices.followUpsDue ? marks : [], plans: plans
            )
            input.sendQueueNotices = queueNotices ?? []
            input.plansSendQueue = queueNotices != nil
            input.decisions = messageDecisions?() ?? [:]
            // A test she will read later is worth a reminder; one that cannot be read never stops the rest.
            input.waitingPatchTests = (try? await repository.waitingPatchTests()) ?? []
            let plan = NotificationPlanner.plan(input, texts: NotificationTexts.localized(in: locale))
            await scheduler.replaceScheduled(with: plan)
            scheduledCount = plan.count
        } catch {
            // The vault could not be read (locked): keep what is scheduled; the next change tries again.
        }
    }

    private var businessCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return calendar
    }

    /// How many visits wait for their record now: completed bookings of the last days with nothing written, and
    /// drafts. Only this count goes to the planner.
    private func recordsToWrite(
        clients: [Client], marks: [RecordMark], now: Date, calendar: Calendar
    ) async throws -> Int {
        let days = TimeInterval((RecordPending.unwrittenDays + 1) * 86_400)
        let past = try await appointments.appointments(in: DateInterval(start: now.addingTimeInterval(-days), end: now))
        return RecordPending.make(
            appointments: past, marks: marks, clients: clients, now: now,
            calendar: calendar
        ).items.count
    }
}
