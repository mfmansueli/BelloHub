//
//  FormLinkService.swift
//  BelloHub
//

import Foundation
import Observation

/// Her individual form links (D132): makes one for a client and a form version, gives its address again to share,
/// records that she shared it, cancels it, and knows which answers are new. Read with
/// `@Environment(FormLinkService.self)`; one per signed-in session, created with the inbox Services.
///
/// The server knows only the link's token hash and the published questions (`PublicForm`, never values, indicators,
/// ranges or results); which client a link is for lives only in her vault. The published values change **only after
/// the vault (and, for a new link, the server) confirmed the write**.
@MainActor
@Observable
final class FormLinkService {
    /// Every link she made, oldest first.
    private(set) var links: [FormLink] = []
    private(set) var hasLoaded = false
    /// The links the server refused to turn off, for good: they still open, and her screen says so with Try again. A
    /// later load asks again too.
    private(set) var refusedCancellations: Set<UUID> = []

    @ObservationIgnored let vault: VaultService
    @ObservationIgnored let inbox: any InboxRepository
    @ObservationIgnored private let queue: OutboundQueue?
    /// Her own forms (`FormsService`), wired after both exist; nil sends only the health form.
    @ObservationIgnored weak var forms: (any FormVersionProviding)?
    @ObservationIgnored private let catalogs: any HealthFormCatalogProviding
    @ObservationIgnored let now: @Sendable () -> Date
    /// Asked for and never confirmed, kept so a retry asks for the same id (`FormLink.pendingSince`). Not links yet.
    @ObservationIgnored var unconfirmed: [FormLink] = []
    @ObservationIgnored private var queueToken: UUID?
    @ObservationIgnored private var loadTask: Task<Void, Never>?
    @ObservationIgnored private var readsAgain = false
    /// Changes with every lock or sign-out, so a reading that began before it brings nothing back.
    @ObservationIgnored private var generation = 0
    /// The generation of the latest `load`.
    @ObservationIgnored private var askedIn = 0
    /// When the server was last asked which links were opened, so a burst of loads asks once.
    @ObservationIgnored private var openingsReadAt: Date?
    /// How often the openings are asked at most (P6): the record says "opened" within a minute of the next load.
    static let openingsInterval: TimeInterval = 60

    init(
        vault: VaultService, inbox: any InboxRepository, queue: OutboundQueue?,
        catalogs: any HealthFormCatalogProviding = BundleHealthFormCatalogProvider(),
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.vault = vault
        self.inbox = inbox
        self.queue = queue
        self.catalogs = catalogs
        self.now = now
        queueToken = queue?.observe { [weak self] action, outcome in
            guard case .cancelFormLink(let linkID) = action.kind, let id = UUID(uuidString: linkID) else { return }
            if case .failed = outcome {
                self?.refusedCancellations.insert(id)
            } else {
                Task { await self?.confirmCancelled(id) }
            }
        }
    }

    // MARK: - Reading

    /// Reads her links. A failure keeps what was shown (a locked vault must not blank a record). What the server has
    /// not confirmed is sent again: a link turned off while offline, and a link that was asked for and never confirmed
    /// is forgotten there too once it is too old to retry.
    func load() async {
        askedIn = generation
        if let loadTask {
            // Something may have changed while the list was being read: it is read once more, and this waits for it.
            readsAgain = true
            return await loadTask.value
        }
        let task = Task {
            repeat {
                readsAgain = false
                await read(askedIn)
            } while readsAgain
            loadTask = nil
        }
        loadTask = task
        await task.value
    }

    private func read(_ started: Int) async {
        guard started == generation, let repository = vault.repository,
              let stored = try? await repository.formLinks(), started == generation else { return }
        links = stored.filter { !$0.isPending }
        unconfirmed = stored.filter(\.isPending)
        hasLoaded = true
        for link in links where FormLinkRules.awaitsCancellation(link, now: now()) { sendCancellation(of: link) }
        await forgetStaleAttempts(repository)
        await readOpenings(started, repository: repository)
    }

    /// P6 (D230): asks the server which waiting links the client opened and keeps when, in her vault (a time only).
    /// Best effort and at most once a minute: offline, or with a server that predates it, nothing changes and the
    /// links simply show no "opened".
    private func readOpenings(_ started: Int, repository: any ClientRecordRepository) async {
        let moment = now()
        if let last = openingsReadAt, moment.timeIntervalSince(last) < Self.openingsInterval { return }
        let asked = FormLinkRules.awaitingOpening(links, now: moment)
        guard !asked.isEmpty else { return }
        openingsReadAt = moment
        var opened: [String: Date] = [:]
        for start in stride(from: 0, to: asked.count, by: FormLinkRules.openingsPerCall) {
            let ids = asked[start..<min(start + FormLinkRules.openingsPerCall, asked.count)].map(\.wireID)
            guard let answer = try? await inbox.formLinkOpenings(linkIds: ids) else { return }
            opened.merge(answer) { first, second in min(first, second) }
        }
        guard started == generation else { return }
        for link in asked {
            guard let at = opened[link.wireID] else { continue }
            let current = self.link(id: link.id) ?? link
            let marked = FormLinkRules.opened(current, at: at)
            guard marked != current, (try? await repository.save(marked)) != nil, started == generation else {
                continue
            }
            replace(marked)
        }
    }

    /// Fire-and-forget, for a new answer that arrived (`MailboxService`) and for the app coming back.
    func reload() {
        Task { await load() }
    }

    /// The iPhone cannot reach the server, so what she asked for waits.
    var isOffline: Bool { queue?.waitsForNetwork ?? false }

    func link(id: UUID) -> FormLink? {
        links.first { $0.id == id }
    }

    /// The health form she sends today. One she never opened in Settings has none stored yet: the default for her
    /// professions is stored as version 1 at once, as Settings does, so the answer can always find its questions.
    func currentHealthTemplate(
        professions: [ProfessionID], localization: AppLocalization
    ) async -> HealthFormTemplate? {
        guard let repository = vault.repository else { return nil }
        if let stored = try? await repository.healthFormTemplates(),
           let current = HealthFormTemplateRules.current(of: stored) { return current }
        guard let catalog = try? catalogs.catalog(for: localization) else { return nil }
        return try? await repository.currentHealthFormTemplate(catalog: catalog, professions: professions, now: now())
    }

    /// The links made from one of her forms (any version), newest first.
    func links(ofForm formID: UUID) -> [FormLink] {
        links.filter { $0.target.formID == formID }
            .sorted { ($0.createdAt, $0.id.uuidString) > ($1.createdAt, $1.id.uuidString) }
    }

    /// How many links a form ever had, the ones the server has not confirmed included. Nil while they are not read:
    /// never taken as none.
    func linkCount(ofForm formID: UUID) -> Int? {
        guard hasLoaded else { return nil }
        return (links + unconfirmed).count { $0.target.formID == formID }
    }

    func state(of link: FormLink) -> FormLinkState {
        FormLinkRules.state(of: link, now: now())
    }

    /// The open link already made for this client and form version, so the sheet shows it instead of a second one.
    func openLink(for clientID: UUID, target: FormLinkTarget) -> FormLink? {
        FormLinkRules.openLink(for: clientID, target: target, among: links, now: now())
    }

    // MARK: - Writing

    /// Whether a link for this client and form version is already open, as the vault has it (a lock empties the list in
    /// memory, and her other iPhone may have made it).
    func hasOpenLink(for clientID: UUID, target: FormLinkTarget) async -> Bool {
        let stored = (try? await vault.repository?.formLinks()) ?? links
        return FormLinkRules.openLink(
            for: clientID, target: target, among: stored.filter { !$0.isPending }, now: now()
        ) != nil
    }

    /// Makes the link for `clientID` and `target`, or returns the open one already made for them. Her own forms
    /// need Pro (D121), and their version is locked (`markUsed`, FORMS-A) only once the server has the link: a refusal
    /// leaves the form as it was. The health form is always free. Creating a link sends nothing: it reaches the client
    /// only when she shares it. `visit` is the appointment it is for (D188, H2.2); an open link keeps the one it has.
    @discardableResult
    func create(
        for clientID: UUID, target: FormLinkTarget, visit: FormLinkVisit? = nil
    ) async throws(FormLinkError) -> FormLink {
        if let open = openLink(for: clientID, target: target) { return open }
        guard let repository = vault.repository else { throw .vaultUnavailable }
        let draft = try await prepare(target, repository: repository)
        let attempt: FormLink
        switch try await startAttempt(draft, clientID: clientID, visit: visit, repository: repository) {
        case .open(let link):
            replace(link)
            return link
        case .unconfirmed(let link):
            attempt = link
        }
        let address: FormLinkAddress
        do {
            address = try await publish(attempt, content: publishedContent(of: attempt))
        } catch {
            // No answer, or the server was busy: the link may exist there. The next try asks for this same id.
            if !error.isWorthRetrying { await drop(attempt, repository: repository) }
            throw error
        }
        try await lockVersion(of: attempt, as: draft, repository: repository)
        var made = attempt
        made.expiresAt = address.expiresAt
        made.pendingSince = nil
        do {
            try await repository.save(made)
        } catch {
            // Made on the server and still kept here as unconfirmed: trying again finishes it, with the same id.
            throw .vaultUnavailable
        }
        unconfirmed.removeAll { $0.id == made.id }
        replace(made)
        return made
    }

    /// The address to share. Asked again each time: it is never stored (the same id always gives the same URL).
    func address(of link: FormLink) async throws(FormLinkError) -> FormLinkAddress {
        try await publish(link, content: publishedContent(of: link))
    }

    /// She shared the link (WhatsApp, the share sheet, or copied it). Only what she did: Bello Hub never knows
    /// whether it was delivered or read. False when the vault could not keep it: she shared, and the status would go on
    /// saying it was not sent.
    @discardableResult
    func markShared(_ link: FormLink, via channel: FormLinkChannel) async -> Bool {
        // The link as it is now: the copy her screen holds may be older than the answer it brought.
        let current = self.link(id: link.id) ?? link
        let shared = FormLinkRules.shared(current, via: channel, now: now())
        guard shared != current else { return true }
        guard let repository = vault.repository, (try? await repository.save(shared)) != nil else { return false }
        replace(shared)
        return true
    }

    /// Turns the link off: the request is kept here and sent through the queue (offline or not). Until the server
    /// confirms, the link may still open and the app says so; then it stays in the list as ended. An answer that was
    /// already on its way is filed like any other.
    func cancel(_ link: FormLink) async throws(FormLinkError) {
        guard let repository = vault.repository else { throw .vaultUnavailable }
        let ending = FormLinkRules.cancelRequested(self.link(id: link.id) ?? link, now: now())
        guard ending.cancelRequestedAt != nil else { return }
        do {
            try await repository.save(ending)
        } catch {
            throw .vaultUnavailable
        }
        replace(ending)
        sendCancellation(of: ending)
    }

    /// Asks the server again to turn off a link it had refused to.
    func retryCancel(_ link: FormLink) {
        guard FormLinkRules.awaitsCancellation(self.link(id: link.id) ?? link, now: now()) else { return }
        sendCancellation(of: link)
    }

    /// Lock or sign-out: nothing stays in memory.
    func clear() {
        generation += 1
        links = []
        unconfirmed = []
        refusedCancellations = []
        hasLoaded = false
    }

    // MARK: - Private

    /// An attempt that ends without a link: nobody ever had its address. The server is asked to forget it too, in case
    /// it made it and the answer could not be read.
    func drop(_ attempt: FormLink, repository: any ClientRecordRepository) async {
        guard (try? await repository.deleteFormLink(id: attempt.id)) != nil else { return }
        unconfirmed.removeAll { $0.id == attempt.id }
        sendCancellation(of: attempt)
    }

    private func forgetStaleAttempts(_ repository: any ClientRecordRepository) async {
        for attempt in unconfirmed where !FormLinkRules.isRetryable(attempt, now: now()) {
            await drop(attempt, repository: repository)
        }
    }

    private func sendCancellation(of link: FormLink) {
        let isQueued = queue?.pending.contains { $0.kind == .cancelFormLink(linkId: link.wireID) } ?? false
        refusedCancellations.remove(link.id)
        guard !isQueued else { return }
        queue?.enqueue(.cancelFormLink(linkId: link.wireID))
    }

    /// The server confirmed a link no longer opens. Missed while the vault is locked: the next `load` sends the
    /// request again, which the server takes as done.
    private func confirmCancelled(_ id: UUID) async {
        refusedCancellations.remove(id)
        guard let repository = vault.repository,
              let stored = try? await repository.formLinks().first(where: { $0.id == id }) else { return }
        let ended = FormLinkRules.cancelled(stored, at: now())
        guard ended != stored, (try? await repository.save(ended)) != nil else { return }
        replace(ended)
    }

    private func replace(_ link: FormLink) {
        if let index = links.firstIndex(where: { $0.id == link.id }) {
            links[index] = link
        } else {
            links.append(link)
        }
    }
}
