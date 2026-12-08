//
//  AlertsViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the Alerts tab (2.4), local part: the list worked out from the shared digest, and the state of
/// the notification permission (asked through `PermissionService`; when it was refused, Settings is the only way back,
/// so the tab says so and offers it). The scheduling itself is `NotificationService`'s.
@MainActor
@Observable
final class AlertsViewModel {
    /// What the permission strip says.
    enum PermissionNotice: Equatable, Sendable {
        /// Notifications are on: no strip.
        case none
        /// She has not been asked yet.
        case ask
        /// She said no: only Settings can change it.
        case denied
    }

    let settings: CalendarSettings
    private let source: AgendaDigestSource
    /// The send queue at the top (D176); nil in tests that only check the rest.
    private let sendQueueSource: SendQueueSource?
    /// Her region's usual app for messages, for the rows' "Send" or "SMS".
    private let regionChannel: MessagingChannel
    /// What arrives through her link (S8); nil in tests that only check the local part.
    private let inbox: BookingSyncService?
    /// The sealed mailbox (S8); nil in tests that only check the local part. Internal for +Photos.
    let mailbox: MailboxService?
    private let permissions: PermissionService
    private let notifications: NotificationService
    private let settingsOpener: any SettingsOpening
    /// Where a check-in is kept when she marks it handled (FT-10); nil in tests that only check the rest.
    private let vault: VaultService?
    private let photos: any PhotoProcessing
    /// The app's toast (TS-04); nil in tests that do not read it. Internal for +Photos.
    let toasts: ToastService?

    init(
        settings: CalendarSettings, digest: AgendaDigestService, bookingSetup: BookingSetupService,
        permissions: PermissionService, notifications: NotificationService,
        settingsOpener: any SettingsOpening = SystemSettingsOpener(),
        prefs: any NotificationPrefsStoring = InMemoryNotificationPrefsStore(),
        inbox: BookingSyncService? = nil,
        mailbox: MailboxService? = nil,
        queue: FollowUpQueueService? = nil,
        sendQueue: SendQueueService? = nil,
        regionChannel: MessagingChannel = .whatsapp,
        vault: VaultService? = nil,
        photos: any PhotoProcessing = ImageIOPhotoProcessing(),
        toasts: ToastService? = nil
    ) {
        self.toasts = toasts
        self.vault = vault
        self.photos = photos
        self.settings = settings
        self.inbox = inbox
        self.mailbox = mailbox
        self.permissions = permissions
        self.notifications = notifications
        self.settingsOpener = settingsOpener
        let source = AgendaDigestSource(service: digest, bookingSetup: bookingSetup, settings: settings, prefs: prefs)
        self.source = source
        self.regionChannel = regionChannel
        if let queue, let sendQueue {
            sendQueueSource = SendQueueSource(digest: source, followUps: queue, queue: sendQueue)
        } else {
            sendQueueSource = nil
        }
    }

    // MARK: - Reading

    func list(now: Date) -> AlertsList {
        AlertsList.make(from: source.digest(now: now))
    }

    /// The messages to send (D176); empty without the queue.
    func sendQueue(now: Date) -> SendQueue {
        sendQueueSource?.make(now: now) ?? .empty
    }

    /// The app a message to this client opens first: the one she used with her last time, else her region's.
    func channel(for item: SendQueueItem) -> MessagingChannel {
        ClientSendPlan.channel(
            remembered: sendQueueSource?.queue.channel(for: item.client.id), region: regionChannel
        )
    }

    var calendar: Calendar { source.days.calendar }

    /// Records still owed: completed bookings with nothing written, and drafts. The same list as Home's.
    func records(now: Date) -> RecordPending {
        source.records(now: now)
    }

    /// Past visits still booked (`VisitsToClose`): the same list as Home's.
    func toClose(now: Date) -> [Appointment] {
        source.toClose(now: now)
    }

    var clientNames: [UUID: String] { source.clientNames }

    /// Requests and the waitlist from the server; empty when there is no inbox.
    func inboxAlerts(now: Date) -> InboxAlerts {
        guard let inbox else { return .empty }
        return InboxAlerts.make(
            snapshot: inbox.snapshot, answering: inbox.answering, timeZone: settings.timeZone, now: now
        )
    }

    /// Link visits that need her: moves the booking site refused; empty when there is no inbox.
    var attentionAlerts: BookingAttentionAlerts {
        guard let inbox else { return .empty }
        return BookingAttentionAlerts.make(refusedMoves: inbox.refusedMoves, clientNames: clientNames)
            .adding(conflicts: inbox.conflicts, snapshot: inbox.snapshot)
    }

    /// What her clients did through the link since she last looked; empty when there is no inbox.
    func activity(now: Date) -> BookingActivity {
        guard let inbox else { return .empty }
        return BookingActivity.make(
            changes: inbox.snapshot.unseenChanges, visitIDs: inbox.visitIDs, movedFrom: inbox.snapshot.movedFrom,
            clientIDs: clientIDsByPhone, now: now
        )
    }

    /// JOURNEY-07: clients she paused who tried to book, each with her client when the phone matches.
    var attempts: [BookingAttemptAlert] {
        guard let inbox else { return [] }
        return BookingAttemptAlert.make(inbox.snapshot.unseenAttempts, clientIDs: clientIDsByPhone)
    }

    /// D82: link bookings from a phone nobody proved that look like one of her clients, until she answers.
    func identityQuestions(now: Date) -> [UnprovenBookings.Question] {
        guard let inbox else { return [] }
        return UnprovenBookings.questions(
            bookings: inbox.snapshot.bookings, answered: inbox.snapshot.identityAnswered,
            clients: source.service.clients, now: now
        )
    }

    func markAttemptSeen(_ id: String) {
        inbox?.markAttemptSeen(id: id)
    }

    /// Her clients' numbers on file, the only ones a data request's answer goes to (SEC-04).
    private var clientPhones: [UUID: String] {
        Dictionary(
            source.service.clients.compactMap { client in client.phoneE164.map { (client.id, $0) } },
            uniquingKeysWith: { first, _ in first }
        )
    }

    /// Her clients by phone, to match what the server knows only by phone.
    private var clientIDsByPhone: [String: UUID] {
        Dictionary(
            source.service.clients.compactMap { client in client.phoneE164.map { ($0, client.id) } },
            uniquingKeysWith: { first, _ in first }
        )
    }

    /// What her clients sent through the sealed mailbox, each message with its client when known; empty when there
    /// is no mailbox.
    var mailboxAlerts: MailboxAlerts {
        guard let mailbox else { return .empty }
        return MailboxAlerts.make(
            messages: mailbox.messages, undecryptable: mailbox.undecryptable, imports: mailbox.imports,
            clientNames: clientNames, clientPhones: clientPhones, photoOffers: mailbox.photoOffers
        )
    }

    /// The mailbox is opening what arrived: a check-in a notification named may still appear.
    var isMailboxSyncing: Bool { mailbox?.isSyncing ?? false }

    /// A health form that matched no client could not be put into the record she chose.
    private(set) var attachFailed = false
    /// A check-in could not be kept in the record: it stays on Alerts (and on the server) to try again.
    private(set) var keepFailed = false
    /// The check-in being kept, so the button does not save it twice.
    private(set) var keepingID: String?

    func phase(now: Date) -> ScreenPhase {
        source.phase(
            isEmpty: list(now: now).isEmpty && sendQueue(now: now).isEmpty && inboxAlerts(now: now).isEmpty
                && mailboxAlerts.isEmpty && records(now: now).isEmpty && toClose(now: now).isEmpty
                && attentionAlerts.isEmpty && activity(now: now).isEmpty && attempts.isEmpty
                && identityQuestions(now: now).isEmpty
        )
    }

    var notice: PermissionNotice {
        switch permissions.status(of: .notifications) {
        case .granted: .none
        case .notDetermined: .ask
        case .denied: .denied
        }
    }

    // MARK: - Actions

    func start() {
        source.service.startListening()
        Task { await permissions.refresh() }
        // The chats opened elsewhere and the reaction notes, so the queue knows what already went.
        if let followUps = sendQueueSource?.followUps { Task { await followUps.refresh() } }
    }

    /// Back on the tab (a visit she opened from here may have changed): the attention list is read again.
    func appear() {
        Task { await inbox?.refreshRefusedMoves() }
    }

    func retry() {
        Task { await refreshAsync() }
    }

    func refreshAsync() async {
        await source.service.refresh()
        await sendQueueSource?.followUps.refresh()
        await sendQueueSource?.queue.reload()
        await inbox?.syncAsync()
        await mailbox?.syncAsync()
        await permissions.refresh()
    }

    /// She dealt with a check-in or a request, or gave up on an item that does not open: either way it leaves the
    /// list and is acknowledged on the server, so nothing a client sent stays unanswered there.
    ///
    /// The row leaves, so a toast says where it went (I19, I23, I28); no Undo, because the server deletes its copy. A
    /// refusal for good brings the item back with the next sync and says so.
    func resolve(_ item: MailboxAlerts.Item) {
        let lines = AlertsToastLine.resolved(item)
        let refused: @MainActor () -> Void = { [weak self] in self?.toasts?.show(lines.failed.text, kind: .problem) }
        if item.isMessage {
            mailbox?.markHandled(messageID: item.id, onRefused: refused)
        } else {
            mailbox?.dismissUndecryptable(id: item.id, onRefused: refused)
        }
        toasts?.show(lines.done.text)
    }

    /// "Log a reaction" from a check-in: the client's words in the notes, dated when the client sent them (FT-10).
    func incidentPrefill(checkinID: String, locale: Locale) -> IncidentPrefill? {
        guard let message = mailbox?.messages.first(where: { $0.id == checkinID }) else { return nil }
        return CheckinKeeping.prefill(message) { $0.title.resolved(in: locale) }
    }

    /// "Keep in the record" (FT-10): the check-in goes into the client's record, sealed in the vault, with the photo
    /// as a photo of the visit; only then is it marked handled, so the server copy goes after the kept one exists.
    func keep(_ item: MailboxAlerts.Item) {
        Task { await keepAsync(item) }
    }

    func keepAsync(_ item: MailboxAlerts.Item) async {
        guard keepingID == nil, case .checkin(let id, _, _, let photo, let match, _) = item, let who = match,
              let message = mailbox?.messages.first(where: { $0.id == id }), let repository = vault?.repository
        else { return }
        keepingID = id
        defer { keepingID = nil }
        do {
            let records = try await repository.records(for: who.clientID)
            let recordID = CheckinKeeping.recordID(appointmentID: who.appointmentID, in: records)
            let sentAt = CheckinKeeping.sentAt(message)
            var photoID: UUID?
            if let photo {
                let kept = CheckinKeeping.photo(id: UUID(), clientID: who.clientID, recordID: recordID, takenAt: sentAt)
                try await repository.save(kept, data: try await photos.process(photo))
                photoID = kept.id
            }
            let placement = CheckinKeeping.Placement(
                clientID: who.clientID, appointmentID: who.appointmentID, recordID: recordID, photoID: photoID
            )
            guard let checkin = CheckinKeeping.checkin(from: message, placement: placement, id: UUID()) else { return }
            try await repository.save(checkin)
            mailbox?.markHandled(messageID: id) { [weak self] in
                self?.toasts?.show(AlertsToastLine.handleFailed.text, kind: .problem)
            }
            keepFailed = false
            toasts?.show(AlertsToastLine.kept.text)
        } catch {
            keepFailed = true
        }
    }

    func dismissKeepFailure() {
        keepFailed = false
    }

    /// She opened (or dismissed) one change: it leaves "Booking activity".
    func markSeen(bookingID: String) {
        inbox?.markSeen(bookingID: bookingID)
    }

    /// I18: the whole section leaves, so a toast says so, with Undo (local marks only: the seen marks go back).
    func markAllActivitySeen() {
        guard let inbox else { return }
        let before = inbox.markAllSeen()
        toasts?.show(AlertsToastLine.allSeen.text, action: ToastAction(.undo) { inbox.restoreSeen(before) })
    }

    func markImportsSeen() {
        mailbox?.markImportsSeen()
    }

    /// She opened one imported form, or set it aside.
    func markImportSeen(id: String) {
        mailbox?.markImportSeen(id: id)
    }

    /// Nothing named the client of an item and she chose her: a check-in or a request now leads to her record; a
    /// health form goes into that record.
    func choose(clientID: UUID, for itemID: String, isForm: Bool) {
        guard isForm else {
            // I21: the row redraws with her actions; an item that went meanwhile used to fail with no word.
            if mailbox?.assign(messageID: itemID, to: clientID) == false {
                toasts?.show(AlertsToastLine.attachFailed.text, kind: .problem)
            }
            return
        }
        Task { await attachAsync(itemID: itemID, to: clientID) }
    }

    /// I22: the row leaves into her health forms, so a toast says where it went; a failure keeps its alert.
    func attachAsync(itemID: String, to clientID: UUID) async {
        guard let mailbox else { return }
        let attached = await mailbox.attach(itemID: itemID, to: clientID)
        attachFailed = !attached
        if attached { toasts?.show(AlertsToastLine.attached.text) }
    }

    func dismissAttachFailure() {
        attachFailed = false
    }

    /// Shows the system dialog and, when she agrees, schedules the notifications at once.
    func turnOnNotifications() {
        Task { await turnOnNotificationsAsync() }
    }

    func turnOnNotificationsAsync() async {
        guard await permissions.request(.notifications) == .granted else { return }
        await notifications.reschedule()
    }

    func openSettings() {
        settingsOpener.openSettings()
    }
}
