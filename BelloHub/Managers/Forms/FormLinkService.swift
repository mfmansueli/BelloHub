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
    /// Answers to her own forms she has not reviewed yet, any client, newest first.
    private(set) var newResponses: [FormResponse] = []
    private(set) var hasLoaded = false
    private(set) var isLoading = false

    @ObservationIgnored private let vault: VaultService
    @ObservationIgnored private let inbox: any InboxRepository
    @ObservationIgnored private let queue: OutboundQueue?
    /// Her own forms (`FormsService`), wired after both exist; nil sends only the health form.
    @ObservationIgnored weak var forms: (any FormVersionProviding)?
    @ObservationIgnored private let catalogs: any HealthFormCatalogProviding
    @ObservationIgnored private let now: @Sendable () -> Date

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
    }

    // MARK: - Reading

    /// Reads her links and the new answers. A failure keeps what was shown (a locked vault must not blank a record).
    func load() async {
        guard !isLoading, let repository = vault.repository else { return }
        isLoading = true
        defer { isLoading = false }
        guard let stored = try? await repository.formLinks(), let fresh = try? await repository.newFormResponses()
        else { return }
        links = stored
        newResponses = fresh
        hasLoaded = true
    }

    /// Fire-and-forget, for a new answer that arrived (`MailboxService`) and for the app coming back.
    func reload() {
        Task { await load() }
    }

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

    /// What the client's record shows about her links and answers (RECORD-1).
    func status(for clientID: UUID) -> ClientFormsStatus {
        ClientFormsStatus.make(clientID: clientID, links: links, newResponses: newResponses, now: now())
    }

    func state(of link: FormLink) -> FormLinkState {
        FormLinkRules.state(of: link, now: now())
    }

    /// The open link already made for this client and form version, so the sheet shows it instead of a second one.
    func openLink(for clientID: UUID, target: FormLinkTarget) -> FormLink? {
        FormLinkRules.openLink(for: clientID, target: target, among: links, now: now())
    }

    // MARK: - Writing

    /// Makes the link for `clientID` and `target`, or returns the open one already made for them. Her own forms
    /// need Pro (D121) and lock their version first (`markUsed`, FORMS-A); the health form is always free. Creating
    /// a link sends nothing: it reaches the client only when she shares it.
    @discardableResult
    func create(for clientID: UUID, target: FormLinkTarget) async throws(FormLinkError) -> FormLink {
        if let open = openLink(for: clientID, target: target) { return open }
        guard let repository = vault.repository else { throw .vaultUnavailable }
        let draft = try await prepare(target, repository: repository)
        let link = FormLink(
            clientID: clientID, target: draft.target, title: draft.title, questionCount: draft.questionCount,
            createdAt: now(), expiresAt: FormLinkRules.expiry(createdAt: now())
        )
        let address = try await publish(link, form: draft.form)
        var made = link
        made.expiresAt = address.expiresAt
        do {
            try await repository.save(made)
        } catch {
            // The server has a link nobody will ever share: forget it there too.
            queue?.enqueue(.cancelFormLink(linkId: made.wireID))
            throw .vaultUnavailable
        }
        links.append(made)
        return made
    }

    /// The address to share. Asked again each time: it is never stored (the same id always gives the same URL).
    func address(of link: FormLink) async throws(FormLinkError) -> FormLinkAddress {
        let form: PublicForm?
        switch link.target {
        case .health:
            form = nil
        case .custom(let formID, let version):
            guard let stored = forms?.version(version, of: formID) else { throw .formUnavailable }
            form = PublicForm(stored)
        }
        return try await publish(link, form: form)
    }

    /// She shared the link (WhatsApp, the share sheet, or copied it). Only what she did: Bello Hub never knows
    /// whether it was delivered or read.
    func markShared(_ link: FormLink, via channel: FormLinkChannel) async {
        let shared = FormLinkRules.shared(link, via: channel, now: now())
        guard shared != link, let repository = vault.repository else { return }
        guard (try? await repository.save(shared)) != nil else { return }
        replace(shared)
    }

    /// Cancels the link: gone from her phone at once, and from the server through the queue (offline or not), so
    /// the page says it no longer works.
    func cancel(_ link: FormLink) async throws(FormLinkError) {
        guard let repository = vault.repository else { throw .vaultUnavailable }
        do {
            try await repository.deleteFormLink(id: link.id)
        } catch {
            throw .vaultUnavailable
        }
        links.removeAll { $0.id == link.id }
        queue?.enqueue(.cancelFormLink(linkId: link.wireID))
    }

    /// Cancels every link of a client whose data she deleted (the vault already removed them with her).
    func forgetClient(_ clientID: UUID) {
        for link in links where link.clientID == clientID {
            queue?.enqueue(.cancelFormLink(linkId: link.wireID))
        }
        links.removeAll { $0.clientID == clientID }
        newResponses.removeAll { $0.clientID == clientID }
    }

    /// Lock or sign-out: nothing stays in memory.
    func clear() {
        links = []
        newResponses = []
        hasLoaded = false
    }

    // MARK: - Private

    private struct Draft {
        let target: FormLinkTarget
        let title: String
        let questionCount: Int
        let form: PublicForm?
    }

    private func prepare(
        _ target: FormLinkTarget, repository: any ClientRecordRepository
    ) async throws(FormLinkError) -> Draft {
        switch target {
        case .health:
            // The page serves her published health form; the link records the version she has now.
            let templates = (try? await repository.healthFormTemplates()) ?? []
            guard let current = HealthFormTemplateRules.current(of: templates) else { throw .noHealthForm }
            return Draft(
                target: .health(version: current.version), title: "", questionCount: current.questionKeys.count,
                form: nil
            )
        case .custom(let formID, let version):
            guard let forms else { throw .formUnavailable }
            guard !FormLinkRules.needsPro(target, access: forms.currentAccess) else { throw .needsPro }
            guard let stored = forms.version(version, of: formID), !stored.questions.isEmpty else {
                throw .formUnavailable
            }
            do {
                try await forms.markUsed(formID: formID, version: version)
            } catch {
                throw .vaultUnavailable
            }
            return Draft(target: target, title: stored.title, questionCount: stored.questions.count,
                         form: PublicForm(stored))
        }
    }

    private func publish(_ link: FormLink, form: PublicForm?) async throws(FormLinkError) -> FormLinkAddress {
        do {
            return try await inbox.createFormLink(linkId: link.wireID, form: form)
        } catch {
            throw .server((error as? BookingRepositoryError) ?? .rejected)
        }
    }

    private func replace(_ link: FormLink) {
        guard let index = links.firstIndex(where: { $0.id == link.id }) else { return }
        links[index] = link
    }
}
