//
//  FormSendViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of "Send form" (D132): choose the form for one client, create its individual link, then share,
/// copy or cancel it on the link's status. Creating a link sends nothing; it reaches the client only when she shares
/// it, and Bello Hub never claims it was delivered or read.
@MainActor
@Observable
final class FormSendViewModel {
    enum Phase: Equatable {
        case loading
        /// Choosing the form.
        case choosing
        /// The link's status: created, shared, answered or expired.
        case link(UUID)
        /// The client is gone (her data was deleted).
        case missing
    }

    let clientID: UUID
    private(set) var phase = Phase.loading
    private(set) var client: Client?
    private(set) var choices: [FormSendChoice] = []
    private(set) var selectedID: String?
    private(set) var isWorking = false
    /// What went wrong with the last action, shown in place (never a client's name).
    private(set) var errorMessage: String?
    /// The link's address, asked of the server when the status shows (never stored).
    private(set) var address: FormLinkAddress?
    private(set) var isLoadingAddress = false
    /// Her own form needs Pro to send (D121): the Pro sheet.
    var showsPro = false
    /// "Create new form" (Pro): the builder, which comes back with the new form chosen.
    var showsCreate = false
    /// The share sheet with the link.
    var sharing: FormLinkShareRequest?
    /// "Link copied", for the toast and VoiceOver.
    private(set) var copiedAt: Date?

    private let links: FormLinkService
    private let vault: VaultService
    private let forms: (any FormVersionProviding)?
    private let clipboard: any ClipboardWriting
    private let professions: [ProfessionID]
    private let localization: AppLocalization
    private let now: @Sendable () -> Date

    init(
        clientID: UUID, linkID: UUID? = nil, links: FormLinkService, vault: VaultService,
        forms: (any FormVersionProviding)?, professions: [ProfessionID] = [], locale: Locale = InterfaceLocale.current,
        clipboard: any ClipboardWriting = SystemClipboard(), now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.clientID = clientID
        self.links = links
        self.vault = vault
        self.forms = forms
        self.professions = professions
        localization = AppLocalization(locale: locale)
        self.clipboard = clipboard
        self.now = now
        if let linkID { phase = .link(linkID) }
    }

    // MARK: - Derived

    var selected: FormSendChoice? {
        choices.first { $0.id == selectedID }
    }

    /// The link on the status, as the service has it now (shared, answered).
    var link: FormLink? {
        guard case .link(let id) = phase else { return nil }
        return links.link(id: id)
    }

    var linkState: FormLinkState? {
        link.map(links.state(of:))
    }

    var steps: [FormLinkStep] {
        link.map { FormLinkStep.steps(for: $0, now: now()) } ?? []
    }

    /// Her plan lets her make new forms and send them (D121).
    var canCreateForms: Bool {
        forms?.currentAccess.canCreate ?? false
    }

    var currentDate: Date { now() }

    // MARK: - Loading

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        guard let repository = vault.repository else {
            errorMessage = String(interface: LocalizedStringResource("formSend.error.load"))
            if phase == .loading { phase = .choosing }
            return
        }
        guard let loaded = try? await repository.client(id: clientID) else {
            phase = .missing
            return
        }
        client = loaded
        if !links.hasLoaded { await links.load() }
        try? await forms?.load()
        await reloadChoices(preferredID: selectedID)
        if phase == .loading { phase = .choosing }
        if case .link = phase { await loadAddressAsync() }
    }

    func select(_ choice: FormSendChoice) {
        selectedID = choice.id
        errorMessage = nil
    }

    /// "Create new form" came back with a saved form: it is chosen.
    func formCreated(_ form: CustomForm) {
        Task { await reloadChoices(preferredID: form.formID.uuidString) }
    }

    // MARK: - Creating the link

    func createLink() {
        Task { await createLinkAsync() }
    }

    func createLinkAsync() async {
        guard !isWorking, let choice = selected else { return }
        if choice.needsPro {
            showsPro = true
            return
        }
        isWorking = true
        defer { isWorking = false }
        do {
            let made = try await links.create(for: clientID, target: choice.target)
            errorMessage = nil
            phase = .link(made.id)
            await loadAddressAsync()
        } catch {
            if error == .needsPro { showsPro = true } else { errorMessage = Self.text(for: error) }
        }
    }

    /// Back from a link to the list (to send another form).
    func chooseAnother() {
        phase = .choosing
        address = nil
        errorMessage = nil
    }

    // MARK: - The link

    func loadAddress() {
        Task { await loadAddressAsync() }
    }

    func loadAddressAsync() async {
        guard let link, linkState?.isOpen == true, !isLoadingAddress else { return }
        isLoadingAddress = true
        defer { isLoadingAddress = false }
        do {
            address = try await links.address(of: link)
            errorMessage = nil
        } catch {
            errorMessage = Self.text(for: error)
        }
    }

    func copy() {
        guard let link, let address else { return }
        clipboard.write(address.url.absoluteString)
        copiedAt = now()
        Task { await links.markShared(link, via: .copy) }
    }

    func share() {
        guard let address else { return }
        sharing = FormLinkShareRequest(url: address.url)
    }

    /// The share sheet closed: recorded only when she really shared (`channel` non-nil).
    func didShare(via channel: FormLinkChannel?) {
        sharing = nil
        guard let channel, let link else { return }
        Task { await links.markShared(link, via: channel) }
    }

    /// Cancels the link on the status; true when it is gone (the sheet goes back to the list).
    func cancelLinkAsync() async -> Bool {
        guard let link, !isWorking else { return false }
        isWorking = true
        defer { isWorking = false }
        do throws(FormLinkError) {
            try await links.cancel(link)
            address = nil
            phase = .choosing
            return true
        } catch {
            errorMessage = Self.text(for: error)
            return false
        }
    }

    // MARK: - Private

    private func reloadChoices(preferredID: String?) async {
        let health = await links.currentHealthTemplate(professions: professions, localization: localization)
        choices = FormSendChoices.make(
            health: health, forms: forms?.forms ?? [],
            access: forms?.currentAccess ?? FormsAccess(hasPro: false)
        )
        selectedID = FormSendChoices.preselected(in: choices, preferredID: preferredID)?.id
    }

    static func text(for error: FormLinkError) -> String {
        switch error {
        case .needsPro:
            String(interface: LocalizedStringResource("formSend.error.needsPro"))
        case .formUnavailable:
            String(interface: LocalizedStringResource("formSend.error.formUnavailable"))
        case .noHealthForm:
            String(interface: LocalizedStringResource("formSend.error.noHealthForm"))
        case .vaultUnavailable:
            String(interface: LocalizedStringResource("formSend.error.load"))
        case .server(.unreachable):
            String(interface: LocalizedStringResource("formSend.error.offline"))
        case .server(.notPublishedYet):
            // The page opens on her booking site, which needs her inbox key published (D132).
            String(interface: LocalizedStringResource("formSend.error.notPublished"))
        case .server(.busy):
            String(interface: LocalizedStringResource("inbox.error.busy"))
        case .server:
            String(interface: LocalizedStringResource("formSend.error.failed"))
        }
    }
}
