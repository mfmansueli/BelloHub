//
//  FormSendViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// "Send form" (FORMS-B, D132): the client and the form, checked together, then the link and its honest states. Opened
/// from a client's record (the client is filled in), from a form's page (the form is) or on a link already made. The
/// client and the form stay chosen through every failure, so trying again is one tap.
@MainActor
@Observable
final class FormSendViewModel {
    enum Phase: Equatable {
        case loading
        /// Choosing who it is for.
        case choosingClient
        /// Choosing the form.
        case choosing
        /// The link's status: created, copied, shared, answered, expired, ending or ended.
        case link(UUID)
        /// The client is gone (their data was deleted).
        case missing
    }

    /// Why the link was not made, as a notice with what to do next.
    enum Problem: Equatable {
        /// No connection: nothing was sent, and trying again asks for the same link.
        case offline
        /// The links open on her booking page, which is not online yet.
        case pageNotOnline
        /// She has no health form to send yet.
        case noHealthForm
        /// Anything else, in words.
        case other(String)
    }

    private(set) var clientID: UUID?
    private(set) var phase = Phase.loading
    private(set) var client: Client?
    private(set) var choices: [FormSendChoice] = []
    private(set) var selectedID: String?
    private(set) var isWorking = false
    private(set) var problem: Problem?
    /// What went wrong on a link's status, shown in place (never a client's name).
    private(set) var errorMessage: String?
    /// The link's address, asked of the server when the status shows (never stored).
    private(set) var address: FormLinkAddress?
    private(set) var isLoadingAddress = false
    /// The status shows a link that was already open: nothing new was made.
    private(set) var reusedOpenLink = false
    /// The form she just made from here: first in the list, with "New".
    private(set) var newFormID: UUID?
    /// Opened with the form already chosen: only that one shows until she asks for the others.
    private(set) var showsOnlySelected: Bool
    /// Her own form needs Pro to send (D121): the Pro sheet.
    var showsPro = false
    /// "Create new form" (Pro): the builder, which comes back with the new form chosen.
    var showsCreate = false
    /// The share sheet with the link.
    var sharing: FormLinkShareRequest?
    /// The answer she opened from the status.
    var answer: FormLinkAnswer?
    /// "Link copied", for the toast and VoiceOver.
    private(set) var copiedAt: Date?

    private let initialLinkID: UUID?
    private let links: FormLinkService
    private let vault: VaultService
    private let forms: (any FormVersionProviding)?
    private let clipboard: any ClipboardWriting
    private let professions: [ProfessionID]
    private let localization: AppLocalization
    private let now: @Sendable () -> Date

    init(
        clientID: UUID?, linkID: UUID? = nil, formID: UUID? = nil, links: FormLinkService, vault: VaultService,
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
        initialLinkID = linkID
        selectedID = formID?.uuidString
        showsOnlySelected = formID != nil
        if let linkID { phase = .link(linkID) }
    }

    // MARK: - Derived

    var selected: FormSendChoice? {
        choices.first { $0.id == selectedID }
    }

    /// The choices to show: the one chosen when she came from a form's page, else all.
    var visibleChoices: [FormSendChoice] {
        guard showsOnlySelected, let selected else { return choices }
        return [selected]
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

    /// "Create link" does something: a form is chosen and nothing she must fix first is in the way.
    var canCreateLink: Bool {
        guard selected != nil, client != nil else { return false }
        switch problem {
        case .pageNotOnline, .noHealthForm: return false
        case .offline, .other, nil: return true
        }
    }

    /// The request to turn it off waits because the iPhone cannot reach the server.
    var isOffline: Bool { links.isOffline }

    var currentDate: Date { now() }

    /// Whether this client already has an open link of the chosen form (the picker marks them).
    func hasOpenLink(_ clientID: UUID) -> Bool {
        guard let target = selected?.target else { return false }
        return links.openLink(for: clientID, target: target) != nil
    }

    // MARK: - Loading

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        guard vault.repository != nil else {
            problem = .other(String(interface: LocalizedStringResource("formSend.error.load")))
            if phase == .loading { phase = .choosing }
            return
        }
        if !links.hasLoaded { await links.load() }
        if clientID == nil, let initialLinkID { clientID = links.link(id: initialLinkID)?.clientID }
        try? await forms?.load()
        await reloadChoices(preferredID: selectedID)
        guard let clientID else {
            if phase == .loading { phase = .choosingClient }
            return
        }
        guard await readClient(clientID) else {
            phase = .missing
            return
        }
        if phase == .loading { phase = .choosing }
        if case .link = phase { await loadAddressAsync() }
    }

    // MARK: - Choosing

    func select(_ choice: FormSendChoice) {
        // A form that needs Pro explains itself at once instead of at the last button (12D).
        guard !choice.needsPro else {
            showsPro = true
            return
        }
        selectedID = choice.id
        problem = nil
    }

    func showAllForms() {
        showsOnlySelected = false
    }

    func changeClient() {
        phase = .choosingClient
    }

    /// Back from the client list without choosing (only when there is a client to go back to).
    func keepClient() {
        guard client != nil else { return }
        phase = .choosing
    }

    /// The client she picked; the form stays chosen. One with this form's link already open shows that link.
    func pick(_ picked: Client) {
        clientID = picked.id
        client = picked
        problem = nil
        phase = .choosing
        guard let target = selected?.target, let open = links.openLink(for: picked.id, target: target) else { return }
        show(open, reused: true)
    }

    /// "Create new form" came back with a saved form: it is first and chosen, for the same client.
    func formCreated(_ form: CustomForm) {
        Task { await formCreatedAsync(form) }
    }

    func formCreatedAsync(_ form: CustomForm) async {
        newFormID = form.formID
        showsOnlySelected = false
        problem = nil
        await reloadChoices(preferredID: form.formID.uuidString)
    }

    /// Pro came back (or ended) while the sheet is open: the same point, with what she may send now.
    func accessChanged() {
        Task { await reloadChoices(preferredID: selectedID) }
    }

    /// Back from fixing what was missing (her booking page, the health form): she can try again.
    func problemMayBeFixed() {
        problem = nil
        Task { await reloadChoices(preferredID: selectedID) }
    }

    // MARK: - Creating the link

    func createLink() {
        Task { await createLinkAsync() }
    }

    func createLinkAsync() async {
        guard !isWorking, let clientID, let choice = selected else { return }
        if choice.needsPro {
            showsPro = true
            return
        }
        isWorking = true
        defer { isWorking = false }
        let wasOpen = links.openLink(for: clientID, target: choice.target) != nil
        do {
            let made = try await links.create(for: clientID, target: choice.target)
            problem = nil
            show(made, reused: wasOpen)
            await loadAddressAsync()
        } catch {
            if error == .needsPro { showsPro = true } else { problem = Self.problem(for: error) }
        }
    }

    /// Back from a link to the list (to send another form).
    func chooseAnother() {
        phase = .choosing
        address = nil
        errorMessage = nil
        reusedOpenLink = false
        showsOnlySelected = false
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

    /// Turns the link on the status off. The status says the truth: ending until the server confirms, then ended.
    func cancelLink() {
        Task { await cancelLinkAsync() }
    }

    func cancelLinkAsync() async {
        guard let link, !isWorking else { return }
        isWorking = true
        defer { isWorking = false }
        do throws(FormLinkError) {
            try await links.cancel(link)
            address = nil
            errorMessage = nil
        } catch {
            errorMessage = Self.text(for: error)
        }
    }

    /// The answer the link brought, opened over the sheet's own stack.
    func openAnswer() {
        guard let link, let answerID = link.answerID else { return }
        answer = FormLinkAnswer(clientID: link.clientID, answerID: answerID, isHealth: link.target.isHealth)
    }

    // MARK: - Private

    private func show(_ link: FormLink, reused: Bool) {
        reusedOpenLink = reused
        address = nil
        errorMessage = nil
        phase = .link(link.id)
        if reused { loadAddress() }
    }

    private func readClient(_ id: UUID) async -> Bool {
        guard let loaded = try? await vault.repository?.client(id: id) else { return false }
        client = loaded
        return true
    }

    private func reloadChoices(preferredID: String?) async {
        let health = await links.currentHealthTemplate(professions: professions, localization: localization)
        choices = FormSendChoices.make(
            health: health, forms: forms?.forms ?? [],
            access: forms?.currentAccess ?? FormsAccess(hasPro: false), newFormID: newFormID
        )
        selectedID = FormSendChoices.preselected(in: choices, preferredID: preferredID)?.id
    }

    private static func problem(for error: FormLinkError) -> Problem {
        switch error {
        case .server(.unreachable): .offline
        case .server(.notPublishedYet): .pageNotOnline
        case .noHealthForm: .noHealthForm
        default: .other(text(for: error))
        }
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
