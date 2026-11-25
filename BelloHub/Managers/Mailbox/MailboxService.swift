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
///   names its client (`MailboxClientMatcher`) so the card can open her record, and a check-in that reports a
///   reaction or some irritation raises a generic local alert too ("A client reports a reaction", no name), once;
/// - anything that does not open or does not read is remembered by id and time (`UndecryptableItem`), left on the
///   server until its TTL, and the inbox asks her to have the client send it again.
@MainActor
@Observable
final class MailboxService {
    /// Check-ins and data requests opened on the phone, waiting for her. In memory only (a check-in may carry a photo).
    private(set) var messages: [MailboxMessage] = []
    private(set) var undecryptable: [UndecryptableItem] = []
    /// Forms imported and not yet opened from the inbox.
    private(set) var imports: [HealthFormImport] = []
    /// Check-ins already announced on the lock screen, so a relaunch (the item is opened again) does not ring twice.
    @ObservationIgnored private var announced: [String] = []
    private(set) var isSyncing = false
    private(set) var errorMessage: String?

    @ObservationIgnored private let repository: any InboxRepository
    @ObservationIgnored private let opener: MailboxItemOpener
    @ObservationIgnored private let vault: VaultService
    @ObservationIgnored private let queue: OutboundQueue
    @ObservationIgnored private let bookings: BookingSyncService
    @ObservationIgnored private let resolver: MailboxClientResolver
    @ObservationIgnored private let notifier: any ImmediateNotifying
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let now: @Sendable () -> Date
    @ObservationIgnored private var userID: String?
    @ObservationIgnored private var syncTask: Task<Void, Never>?

    init(
        repository: any InboxRepository,
        keys: any InboxKeyOpening,
        vault: VaultService,
        queue: OutboundQueue,
        bookings: BookingSyncService,
        notifier: any ImmediateNotifying = UserNotificationPoster(),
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
        syncNow()
    }

    /// Lock or sign-out: nothing opened stays in memory.
    func stopListening() {
        syncTask?.cancel()
        syncTask = nil
        userID = nil
        messages = []
        undecryptable = []
        imports = []
        announced = []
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
        case .checkin, .datarequest:
            guard var message = MailboxMessage.decode(
                plaintext, kind: kind, id: item.id, bookingId: item.bookingId, receivedAt: item.createdAt
            ) else { return record(item, .badPayload) }
            message.match = try? await resolver.match(for: message)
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

    /// The booking the form answers names the client; a schema-1 form from a booking the phone no longer has may
    /// still match by the name it carried.
    private func processIntake(_ plaintext: Data, item: MailboxItem) async {
        guard let payload = try? IntakePayload.decode(plaintext) else { return record(item, .badPayload) }
        guard vault.repository != nil else { return }
        do {
            let bookingID = payload.bookingId.isEmpty ? item.bookingId : payload.bookingId
            guard let clientID = try await resolver.match(bookingID: bookingID, name: payload.clientName)?.clientID
            else { return record(item, .unmatched) }
            await importIntake(payload, item: item, clientID: clientID)
        } catch {
            errorMessage = BookingSyncService.text(for: error)
        }
    }

    /// Writes the form into `clientID`'s record once, acknowledges it and announces it. True when it is in the record.
    @discardableResult
    private func importIntake(_ payload: IntakePayload, item: MailboxItem, clientID: UUID) async -> Bool {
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
            forget(item.id)
            queue.enqueue(.acknowledgeMailboxItem(itemId: item.id))
            guard imported else { return true }
            imports.append(HealthFormImport(id: item.id, clientID: clientID, formID: form.id, at: now()))
            persist()
            await notifier.post(
                id: "bello.mailbox.\(item.id)", threadID: "bello.mailbox",
                title: String(interface: LocalizedStringResource(
                    "push.mailbox.form.title", defaultValue: "Health form received"
                )),
                body: String(interface: LocalizedStringResource(
                    "push.mailbox.form.body", defaultValue: "A client sent a health form."
                )),
                // A tap opens the client's record, where the form now is (T1).
                userInfo: NotificationRoute.userInfo(local: NotificationRoute.healthFormKind, id: clientID.uuidString)
            )
            return true
        } catch {
            errorMessage = BookingSyncService.text(for: error)
            return false
        }
    }

    /// Messages that arrived before their visit or client was on the phone are matched again on every sync.
    private func matchMessages() async {
        for message in messages where message.match == nil {
            guard let found = try? await resolver.match(for: message),
                  let index = messages.firstIndex(where: { $0.id == message.id }) else { continue }
            messages[index].match = found
        }
    }

    /// A check-in that reports a reaction or some irritation rings once, with the event only: never her name, the
    /// service or the time (docs/06 section 8). A tap opens its card in Alerts.
    private func announce(_ message: MailboxMessage) async {
        guard case .checkin(let feeling, _, _) = message.content, !announced.contains(message.id),
              let words = MailboxAnnouncement.checkIn(feeling: feeling) else { return }
        announced.append(message.id)
        persist()
        await notifier.post(
            id: "bello.mailbox.\(message.id)", threadID: "bello.mailbox", title: String(interface: words.title),
            body: String(interface: words.body),
            userInfo: NotificationRoute.userInfo(local: NotificationRoute.checkInKind, id: message.id)
        )
    }

    private func record(_ item: MailboxItem, _ reason: UndecryptableItem.Reason) {
        undecryptable.removeAll { $0.id == item.id }
        undecryptable.append(UndecryptableItem(id: item.id, kind: item.kind, reason: reason, at: now()))
        persist()
    }

    private func forget(_ id: String) {
        guard undecryptable.contains(where: { $0.id == id }) else { return }
        undecryptable.removeAll { $0.id == id }
        persist()
    }

    // MARK: - Storage (ids and times only)

    private struct Stored: Codable {
        var undecryptable: [UndecryptableItem] = []
        var imports: [HealthFormImport] = []
        /// Optional: stores written before check-ins were announced have none.
        var announced: [String]?
    }

    private func persist() {
        guard let userID else { return }
        // Only the newest ids: an item leaves the server within days, so older ones can never come back.
        let stored = Stored(undecryptable: undecryptable, imports: imports, announced: Array(announced.suffix(50)))
        defaults.set(try? JSONEncoder().encode(stored), forKey: Self.key(userID))
    }

    private static func load(_ defaults: UserDefaults, key: String) -> Stored? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(Stored.self, from: data)
    }

    private static func key(_ userID: String) -> String { DefaultsKey.mailboxUndecryptable + "." + userID }
}

// MARK: - Her actions

extension MailboxService {
    /// She dealt with a check-in or a data request: it leaves the inbox and the server.
    func markHandled(messageID: String) {
        messages.removeAll { $0.id == messageID }
        queue.enqueue(.acknowledgeMailboxItem(itemId: messageID))
    }

    /// She gave up on an item that does not open: it leaves the list and the server.
    func dismissUndecryptable(id: String) {
        undecryptable.removeAll { $0.id == id }
        persist()
        queue.enqueue(.acknowledgeMailboxItem(itemId: id))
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

    /// Nothing named the client of a check-in or a request, and she chose her: the card now opens that record. In
    /// memory, like the message.
    func assign(messageID: String, to clientID: UUID) {
        guard let index = messages.firstIndex(where: { $0.id == messageID }) else { return }
        messages[index].match = MailboxClientMatch(clientID: clientID)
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
