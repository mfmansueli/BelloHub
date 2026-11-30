//
//  MailboxService.swift
//  BelloHub
//

import Foundation
import Observation

/// Her sealed mailbox (docs/06-PRIVACY-SECURITY.md section 3.5): the only code that holds the inbox private key while
/// an envelope is open (docs/04-ARCHITECTURE.md, boundary 3). `sync()` runs on start, on a silent push, on foreground
/// and on pull-to-refresh. For each item: fetch the envelope, find the key by `keyId`, open, read the payload, then:
/// - a health form goes into the client's record **once per item** (`importHealthForm` is idempotent by item id, so a
///   crash between the import and the acknowledge is safe), is acknowledged through the `OutboundQueue`, and raises
///   a generic local alert ("A client sent her health form", no name);
/// - a check-in or a data request is shown in the inbox until she marks it handled, and only then acknowledged; it
///   names its client (`MailboxClientMatcher`) so the card can open her record, and a check-in also raises a generic
///   local alert ("A client sent a check-in", no name, no answer; a data request "A client sent a request about their
///   data"), once, when her switch is on;
/// - both alerts wait for the end of her quiet hours (`NotificationPrefs.quietHours`), and since D67 they are only the
///   fallback: once the server is known to ring for new items (its push carried `alerted`), or its alert for the item
///   is still shown, the app does not ring a second time (`MailboxLocalAlert`);
/// - anything that does not open or does not read is remembered by id and time (`UndecryptableItem`), left on the
///   server until its TTL, and the inbox asks her to have the client send it again.
@MainActor
@Observable
final class MailboxService {
    /// Check-ins and data requests opened on the phone, waiting for her. In memory only (a check-in may carry a photo).
    /// Set only here and by +Answers (her answers to them).
    var messages: [MailboxMessage] = []
    var undecryptable: [UndecryptableItem] = []
    /// Forms imported and not yet opened from the inbox.
    private(set) var imports: [HealthFormImport] = []
    /// JOURNEY-01: what she did about each open data request, by item id (+DataRequests).
    var dataRequests: [String: DataRequestProgress] = [:]
    /// JOURNEY-01: the data requests she marked handled, newest last (+DataRequests).
    var answeredRequests: [AnsweredDataRequest] = []
    /// Check-ins and data requests already announced on the lock screen, so a relaunch (the item is opened again) does
    /// not ring twice.
    @ObservationIgnored private var announced: [String] = []
    /// The server rings for new items (D67, learned from a push that carried `alerted`): the app's alerts stay quiet.
    @ObservationIgnored private var serverAlerts = false
    /// The items whose server alert is in Notification Center, read once per sync.
    @ObservationIgnored private var deliveredAlerts: Set<String> = []
    /// TS-04: who hears an acknowledgement refused for good, by action id (+DataRequests' `didFinish`).
    @ObservationIgnored var refusalHandlers: [UUID: @MainActor () -> Void] = [:]
    private(set) var isSyncing = false
    private(set) var errorMessage: String?

    @ObservationIgnored private let repository: any InboxRepository
    @ObservationIgnored private let opener: MailboxItemOpener
    @ObservationIgnored private let vault: VaultService
    /// Internal for +DataRequests, which keeps and resends a refused server deletion (D74).
    @ObservationIgnored let queue: OutboundQueue
    @ObservationIgnored private let bookings: BookingSyncService
    @ObservationIgnored private let resolver: MailboxClientResolver
    @ObservationIgnored private let notifier: any ImmediateNotifying
    @ObservationIgnored private let delivered: (any DeliveredAlertsReading)?
    @ObservationIgnored private let prefs: any NotificationPrefsStoring
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let now: @Sendable () -> Date
    @ObservationIgnored private var userID: String?
    @ObservationIgnored private var syncTask: Task<Void, Never>?
    /// The queue's outcomes, observed while listening, so a refused server deletion reaches its data request (D74).
    @ObservationIgnored private var queueToken: UUID?
    /// D132: an answer came through a form link (her own form or the health form) and was filed: the link service
    /// reads the links and the new answers again. Wired by `InboxServices`.
    @ObservationIgnored var formLinkAnswered: (@MainActor () -> Void)?
    /// Her own forms (`FormsService`), for the version an answer was given to; set by `AppDependencies`. Without it
    /// an answer waits, unmatched, and is tried again on the next sync.
    @ObservationIgnored weak var forms: (any FormVersionProviding)?

    init(
        repository: any InboxRepository,
        keys: any InboxKeyOpening,
        vault: VaultService,
        queue: OutboundQueue,
        bookings: BookingSyncService,
        notifier: any ImmediateNotifying = UserNotificationPoster(),
        delivered: (any DeliveredAlertsReading)? = nil,
        prefs: (any NotificationPrefsStoring)? = nil,
        defaults: UserDefaults = .standard,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.repository = repository
        opener = MailboxItemOpener(keys: keys)
        self.vault = vault
        self.queue = queue
        self.bookings = bookings
        resolver = MailboxClientResolver(vault: vault, bookings: bookings)
        self.notifier = notifier
        self.delivered = delivered
        // Her switches live in the same defaults suite as everything else of the session (UI tests use their own).
        self.prefs = prefs ?? DefaultsNotificationPrefsStore(defaults: defaults)
        self.defaults = defaults
        self.now = now
    }

    // MARK: - Listening

    func startListening(userId: String) {
        guard userID != userId else { return }
        stopListening()
        userID = userId
        let stored: Stored = Self.load(defaults, key: Self.key(userId)) ?? Stored()
        undecryptable = stored.undecryptable
        imports = stored.imports
        announced = stored.announced ?? []
        serverAlerts = stored.serverAlerts ?? false
        dataRequests = stored.dataRequests ?? [:]
        answeredRequests = stored.answeredRequests ?? []
        queueToken = queue.observe { [weak self] action, outcome in self?.didFinish(action, outcome) }
        syncNow()
    }

    /// Lock or sign-out: nothing opened stays in memory.
    func stopListening() {
        syncTask?.cancel()
        syncTask = nil
        queue.stopObserving(queueToken)
        queueToken = nil
        userID = nil
        messages = []
        undecryptable = []
        imports = []
        announced = []
        serverAlerts = false
        dataRequests = [:]
        answeredRequests = []
        deliveredAlerts = []
        errorMessage = nil
        isSyncing = false
    }

    func clearForSignOut(userID: String) {
        defaults.removeObject(forKey: Self.key(userID))
        stopListening()
    }

    // MARK: - Sync

    /// Fire-and-forget (a silent push, the app coming to the foreground).
    func syncNow() {
        guard syncTask == nil else { return }
        syncTask = Task { [weak self] in
            await self?.syncAsync()
            self?.syncTask = nil
        }
    }

    func syncAsync() async {
        guard let userID, !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false }
        await waitForFirstBookingSync()
        let items: [MailboxItem]
        do {
            items = try await repository.mailboxItems(uid: userID)
        } catch {
            errorMessage = BookingSyncService.text(for: error)
            return
        }
        errorMessage = nil
        await readDeliveredAlerts(before: items)
        for item in items where self.userID == userID {
            if let known = undecryptable.first(where: { $0.id == item.id }), known.reason != .unmatched { continue }
            if messages.contains(where: { $0.id == item.id }) { continue }
            await process(item)
        }
        await matchMessages()
        queue.flush()
    }

    /// A form names its client through its booking: when the session starts, the bookings' first sync runs at the same
    /// time as this one, and a form matched before it lands would wait as "unmatched" until the next push or
    /// foreground. So the first mailbox sync waits for it, at most about five seconds (a failed booking sync ends the
    /// wait too: `isLoading` turns false either way).
    private func waitForFirstBookingSync() async {
        for _ in 0..<100 where bookings.isLoading {
            try? await Task.sleep(for: .milliseconds(50))
        }
    }

    // MARK: - One item

    private func process(_ item: MailboxItem) async {
        guard let opened = await withEnvelope(item) else { return }
        let plaintext: Data
        do {
            guard let data = try opener.plaintext(of: opened) else { return }
            plaintext = data
        } catch {
            return record(item, error.reason)
        }
        guard let kind = opened.envelope?.mailboxKind else { return record(item, .unsupported) }
        switch kind {
        case .intake:
            await processIntake(plaintext, item: item)
        case .form:
            await processFormAnswer(plaintext, item: item)
        case .checkin, .datarequest:
            guard var message = MailboxMessage.decode(
                plaintext, kind: kind, id: item.id, bookingId: item.bookingId, receivedAt: item.createdAt
            ) else { return record(item, .badPayload) }
            if let finding = try? await resolver.find(for: message) { message.apply(finding) }
            messages.append(message)
            forget(item.id)
            await announce(message)
        }
    }

    /// The item with its envelope: a large one is fetched with `getMailboxItem`. Nil when the server did not answer.
    private func withEnvelope(_ item: MailboxItem) async -> MailboxItem? {
        guard item.envelope == nil else { return item }
        do {
            var fetched = item
            fetched.envelope = try await repository.mailboxItem(id: item.id).envelope
            return fetched
        } catch {
            errorMessage = BookingSyncService.text(for: error)
            return nil
        }
    }

    /// SEC-03: filed by itself only through her own visit of the booking the server tied to the item (`item.bookingId`;
    /// another id inside the envelope leaves it unmatched). Who it only looks like waits for her to confirm (D82).
    private func processIntake(_ plaintext: Data, item: MailboxItem) async {
        guard let payload = try? IntakePayload.decode(plaintext) else { return record(item, .badPayload) }
        guard vault.repository != nil else { return }
        if item.formLinkId != nil || payload.linkId != nil { return await processLinkedIntake(payload, item: item) }
        guard payload.bookingId.isEmpty || payload.bookingId == item.bookingId else { return record(item, .unmatched) }
        do {
            let finding = try await resolver.find(bookingID: item.bookingId, name: payload.clientName)
            guard let clientID = finding.match?.clientID else {
                return record(item, .unmatched, likely: finding.likely?.clientID)
            }
            await importIntake(payload, item: item, clientID: clientID)
        } catch {
            errorMessage = BookingSyncService.text(for: error)
        }
    }

    /// Writes the form into `clientID`'s record once, acknowledges it and announces it. True when it is in the record.
    @discardableResult
    private func importIntake(
        _ payload: IntakePayload, item: MailboxItem, clientID: UUID, link: FormLink? = nil
    ) async -> Bool {
        guard let repository = vault.repository else { return false }
        do {
            let version: Int
            if let known = payload.formVersion {
                version = known
            } else {
                version = HealthFormTemplateRules.current(of: try await repository.healthFormTemplates())?.version ?? 1
            }
            let form = HealthForm(
                id: UUID(), clientID: clientID, formVersion: version, filledBy: .client,
                isForMinor: payload.isForMinor, signedAt: payload.submittedAt ?? item.createdAt,
                importedFromItemID: item.id, answers: payload.answers, minorName: payload.minorName
            )
            let imported = try await repository.importHealthForm(form)
            if let link { try await answer(link, with: form.id, at: payload.submittedAt ?? item.createdAt) }
            forget(item.id)
            queue.enqueue(.acknowledgeMailboxItem(itemId: item.id))
            guard imported else { return true }
            imports.append(HealthFormImport(id: item.id, clientID: clientID, formID: form.id, at: now()))
            persist()
            guard ringsLocally(for: item.id) else { return true }
            await notifier.post(MailboxNotification.healthForm(
                itemID: item.id, clientID: clientID, prefs: prefs.load(), now: now(), calendar: .current
            ))
            return true
        } catch {
            errorMessage = BookingSyncService.text(for: error)
            return false
        }
    }

    // MARK: - Form links (D132)

    /// The link the server tied to the item, as this iPhone made it. SEC-03 again: the link id inside the envelope
    /// must be the one the server bound the item to, and only a link she made names the client. Nil (and the item
    /// waits as unmatched, retried on every sync) when the link is not on this phone yet (another iPhone made it and
    /// the vault has not synced) or was cancelled.
    private func link(for item: MailboxItem, payloadLinkID: String?) async -> FormLink? {
        guard let bound = item.formLinkId?.lowercased(), payloadLinkID?.lowercased() == bound,
              let id = UUID(uuidString: bound), let repository = vault.repository,
              let links = try? await repository.formLinks()
        else { return nil }
        return links.first { $0.id == id }
    }

    /// A health form sent through a form link: filed into the client the link was made for.
    private func processLinkedIntake(_ payload: IntakePayload, item: MailboxItem) async {
        guard let link = await link(for: item, payloadLinkID: payload.linkId), link.target.isHealth else {
            return record(item, .unmatched)
        }
        if await importIntake(payload, item: item, clientID: link.clientID, link: link) { formLinkAnswered?() }
    }

    /// Her own form answered through its link: kept sealed with the client, against the version it was given on.
    /// An answer to a version this iPhone does not have waits as unmatched (the vault may not have synced it yet).
    private func processFormAnswer(_ plaintext: Data, item: MailboxItem) async {
        guard let payload = try? FormAnswersPayload.decode(plaintext) else { return record(item, .badPayload) }
        guard let repository = vault.repository else { return }
        guard let link = await link(for: item, payloadLinkID: payload.linkID.uuidString),
              link.target == .custom(formID: payload.formID, version: payload.version)
        else { return record(item, .unmatched) }
        do {
            if let forms, forms.version(payload.version, of: payload.formID) == nil { try? await forms.load() }
            guard let form = forms?.version(payload.version, of: payload.formID) else {
                return record(item, .unmatched)
            }
            let submittedAt = payload.submittedAt ?? item.createdAt
            let response = FormResponse(
                clientID: link.clientID, formID: payload.formID, version: payload.version,
                answers: FormResponseRules.kept(payload.answers, for: form), linkID: link.id,
                sourceItemID: item.id, localeID: payload.localeID, submittedAt: submittedAt, receivedAt: now()
            )
            let imported = try await repository.importFormResponse(response)
            try await answer(link, with: response.id, at: submittedAt)
            forget(item.id)
            queue.enqueue(.acknowledgeMailboxItem(itemId: item.id))
            formLinkAnswered?()
            guard imported, ringsLocally(for: item.id) else { return }
            await notifier.post(MailboxNotification.formAnswer(
                itemID: item.id, clientID: link.clientID, prefs: prefs.load(), now: now(), calendar: .current
            ))
        } catch {
            errorMessage = BookingSyncService.text(for: error)
        }
    }

    /// Records on the link that it brought its answer (once: a second answer never replaces the first).
    private func answer(_ link: FormLink, with answerID: UUID, at date: Date) async throws {
        guard let repository = vault.repository else { return }
        let answered = FormLinkRules.answered(link, answerID: answerID, at: date)
        guard answered != link else { return }
        try await repository.save(answered)
    }

    /// Messages that arrived before their visit or client was on the phone are matched again on every sync.
    private func matchMessages() async {
        for message in messages where message.match == nil {
            guard let found = try? await resolver.find(for: message),
                  let index = messages.firstIndex(where: { $0.id == message.id }) else { continue }
            messages[index].apply(found)
        }
    }

    /// A check-in rings once while her "Client check-ins" switch is on, a data request always (D71), with the event
    /// only: never the client's name, the service, the time, what she answered or what she asks (docs/06 section 8).
    /// A tap opens its card in Alerts.
    private func announce(_ message: MailboxMessage) async {
        guard !announced.contains(message.id), ringsLocally(for: message.id) else { return }
        let alert: LocalAlert? = switch message.content {
        case .checkin:
            MailboxNotification.checkIn(itemID: message.id, prefs: prefs.load(), now: now(), calendar: .current)
        case .dataRequest:
            MailboxNotification.dataRequest(itemID: message.id, prefs: prefs.load(), now: now(), calendar: .current)
        }
        guard let alert else { return }
        announced.append(message.id)
        persist()
        await notifier.post(alert)
    }

    // MARK: - Server alerts (D67)

    /// The app's own alert for `itemID` is only the fallback of a server that does not ring (`MailboxLocalAlert`).
    private func ringsLocally(for itemID: String) -> Bool {
        MailboxLocalAlert.rings(itemID: itemID, serverAlerts: serverAlerts, delivered: deliveredAlerts)
    }

    /// Notification Center is read only when something new may ring: a server alert there for an item also says the
    /// server rings for every item.
    private func readDeliveredAlerts(before items: [MailboxItem]) async {
        let new = items.contains { item in !messages.contains { $0.id == item.id } }
        guard new, let delivered else { return }
        deliveredAlerts = await delivered.alertedMailboxItemIDs()
        if !deliveredAlerts.isEmpty { serverDidAlert() }
    }

    private func record(_ item: MailboxItem, _ reason: UndecryptableItem.Reason, likely: UUID? = nil) {
        undecryptable.removeAll { $0.id == item.id }
        let entry = UndecryptableItem(id: item.id, kind: item.kind, reason: reason, at: now(), likelyClientID: likely)
        undecryptable.append(entry)
        persist()
    }

    private func forget(_ id: String) {
        guard undecryptable.contains(where: { $0.id == id }) else { return }
        undecryptable.removeAll { $0.id == id }
        persist()
    }

    // MARK: - Storage (ids and times only)

    /// The service's clock, for +DataRequests.
    func currentDate() -> Date { now() }

    /// Kept per user at once; internal so +DataRequests saves its steps the same way.
    func persist() {
        guard let userID else { return }
        // Only the newest ids: an item leaves the server within days, so older ones can never come back.
        let stored = Stored(
            undecryptable: undecryptable, imports: imports, announced: Array(announced.suffix(50)),
            serverAlerts: serverAlerts ? true : nil, dataRequests: dataRequests.isEmpty ? nil : dataRequests,
            answeredRequests: answeredRequests.isEmpty ? nil : Array(answeredRequests.suffix(20))
        )
        defaults.set(try? JSONEncoder().encode(stored), forKey: Self.key(userID))
    }
}

// MARK: - Her actions

extension MailboxService {
    /// A push for a new item showed the server's alert (D67): from now on the app's own alerts stay quiet, for this
    /// item and every later one. Kept per user with the mailbox's ids.
    func serverDidAlert() {
        guard !serverAlerts else { return }
        serverAlerts = true
        persist()
    }

    /// She opened the imported forms from the inbox.
    func markImportsSeen() {
        imports = []
        persist()
    }

    /// She opened (or set aside) one imported form: only that one leaves the inbox.
    func markImportSeen(id: String) {
        imports.removeAll { $0.id == id }
        persist()
    }

    /// A health form that matched no client: she chose the client, so it is opened again and imported into that
    /// record, then acknowledged like any other form. False when it could not be opened or read again (it stays in
    /// the list) or the vault is closed.
    @discardableResult
    func attach(itemID: String, to clientID: UUID) async -> Bool {
        guard userID != nil, undecryptable.contains(where: { $0.id == itemID && $0.reason == .unmatched }) else {
            return false
        }
        do {
            let item = try await repository.mailboxItem(id: itemID)
            guard let plaintext = try? opener.plaintext(of: item), let payload = try? IntakePayload.decode(plaintext)
            else { return false }
            return await importIntake(payload, item: item, clientID: clientID)
        } catch {
            errorMessage = BookingSyncService.text(for: error)
            return false
        }
    }
}
