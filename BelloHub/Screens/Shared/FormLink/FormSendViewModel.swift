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
        /// The client could not be read: an error with Try again, never "gone".
        case failed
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
    /// The form she came with, or had chosen, is not offered any more: it is said and she chooses, never another one
    /// in its place.
    private(set) var unofferedID: String?
    /// Her own forms could not be read: said with Try again, never as if she had none.
    private(set) var formsFailed = false
    var isWorking = false
    /// What she is looking for among the forms.
    var query = ""
    private(set) var problem: Problem?
    /// What went wrong on a link's status, shown in place (never a client's name).
    var errorMessage: String?
    /// The link's address, asked of the server when the status shows (never stored).
    var address: FormLinkAddress?
    /// The link whose address was asked for and has not come yet.
    var addressAskedFor: UUID?
    /// The status shows a link that was already open: nothing new was made.
    private(set) var reusedOpenLink = false
    /// The form she just made from here: first in the list, with "New".
    private(set) var newFormID: UUID?
    /// Opened with the form already chosen: only that one shows until she asks for the others.
    private(set) var showsOnlySelected: Bool
    /// Her own form needs Pro to send (D121): the Pro sheet.
    var showsPro = false
    /// "Or create one now" (Pro): Blank or From a template, then the builder, which comes back with the new form
    /// chosen.
    var creating: FormSendCreateStart?
    /// The answer she opened from the status.
    var answer: FormLinkAnswer?
    /// "Link copied", for the toast and VoiceOver.
    var copiedAt: Date?
    /// A form to answer, or a consent to sign ("Ask for a signature", D188 G).
    let purpose: FormSendPurpose
    /// The client's visits still to come (D188, H2.2), soonest first.
    private(set) var visits: [Appointment] = []
    /// The visit the link goes to; nil for none. Starts on the next one.
    var visitID: UUID?

    /// The form she tapped that needs Pro: chosen for her when Pro comes back (12E).
    private var wantedID: String?

    private let initialLinkID: UUID?
    let links: FormLinkService
    /// Opens the client's chat with the link, or the share sheet (D179); how it left is kept on the link.
    let sender: ClientSendViewModel
    private let vault: VaultService
    private let forms: (any FormVersionProviding)?
    let clipboard: any ClipboardWriting
    private let professions: [ProfessionID]
    private let localization: AppLocalization
    /// Who the link's message is from, and the language her messages are in.
    let professionalName: String
    let messageLocalization: AppLocalization
    let now: @Sendable () -> Date
    private let clientReader: @MainActor (VaultService, UUID) async throws -> Client?
    private let visitsReader: @MainActor (VaultService, UUID) async throws -> [Appointment]
    /// Her time zone: every time in the agenda is hers.
    private let timeZoneID: String

    init(
        clientID: UUID?, linkID: UUID? = nil, formID: UUID? = nil, links: FormLinkService, vault: VaultService,
        forms: (any FormVersionProviding)?, profile: ProfessionalProfile? = nil,
        locale: Locale = InterfaceLocale.current, clipboard: any ClipboardWriting = SystemClipboard(),
        sender: ClientSendViewModel? = nil, now: @escaping @Sendable () -> Date = { Date() },
        purpose: FormSendPurpose = .forms,
        clientReader: @escaping @MainActor (VaultService, UUID) async throws -> Client? = { vault, id in
            guard let repository = vault.repository else { throw VaultRepositoryError.unavailable }
            return try await repository.client(id: id)
        },
        visitsReader: @escaping @MainActor (VaultService, UUID) async throws -> [Appointment] = { vault, id in
            guard let repository = vault.repository else { throw VaultRepositoryError.unavailable }
            return try await repository.appointments(for: id)
        }
    ) {
        self.purpose = purpose
        self.visitsReader = visitsReader
        timeZoneID = profile?.timeZoneID ?? TimeZone.current.identifier
        self.clientID = clientID
        self.links = links
        self.vault = vault
        self.forms = forms
        professions = profile?.professions ?? []
        localization = AppLocalization(locale: locale)
        professionalName = profile?.displayName ?? ""
        messageLocalization = profile.flatMap { AppLocalization(rawValue: $0.appLocaleID) } ?? localization
        self.clipboard = clipboard
        self.now = now
        self.clientReader = clientReader
        initialLinkID = linkID
        selectedID = formID?.uuidString
        showsOnlySelected = formID != nil
        // Without the app's services (a preview, a test) the share sheet is the only way.
        self.sender = sender ?? ClientSendViewModel(messages: nil, memory: nil, template: Self.messageTemplate)
        if let linkID { phase = .link(linkID) }
        self.sender.onSent = { [weak self] sent in self?.didSend(sent) }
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

    /// "Create link" does something: a form is chosen and nothing she must fix first is in the way.
    var canCreateLink: Bool {
        guard selected != nil, client != nil else { return false }
        switch problem {
        case .pageNotOnline, .noHealthForm: return false
        case .offline, .other, nil: return true
        }
    }

    /// Said only when her forms were read: otherwise the form may well be there.
    var isFormNotOffered: Bool { unofferedID != nil && !formsFailed }

    /// The request to turn it off waits because the iPhone cannot reach the server.
    var isOffline: Bool { links.isOffline }

    var currentDate: Date { now() }

    /// The visit the link will name (D188, H2.2): the start and her time zone.
    var chosenVisit: FormLinkVisit? {
        FormSendVisits.visit(visits.first { $0.id == visitID }, timeZoneID: timeZoneID)
    }

    /// The client is under 18 (her birth year is known): the guardian signs a consent (D17, 12.3).
    var isMinorClient: Bool {
        guard let client else { return false }
        return ConsentGuardianRules.isMinor(client.birthday, on: now(), calendar: .current) == true
    }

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
        if phase == .failed { phase = initialLinkID.map(Phase.link) ?? .loading }
        guard vault.repository != nil else {
            phase = .failed
            return
        }
        if !links.hasLoaded { await links.load() }
        if clientID == nil, let initialLinkID { clientID = links.link(id: initialLinkID)?.clientID }
        await readForms()
        guard let clientID else {
            if phase == .loading { phase = .choosingClient }
            return
        }
        do {
            guard let loaded = try await clientReader(vault, clientID) else {
                phase = .missing
                return
            }
            client = loaded
        } catch {
            phase = .failed
            return
        }
        await loadVisits(of: clientID)
        if phase == .loading { phase = .choosing }
        if case .link = phase { await loadAddressAsync() }
    }

    // MARK: - Choosing

    func select(_ choice: FormSendChoice) {
        guard !isWorking else { return }
        // A form that needs Pro explains itself at once instead of at the last button (12D).
        guard !choice.needsPro else {
            wantedID = choice.id
            showsPro = true
            return
        }
        wantedID = nil
        unofferedID = nil
        selectedID = choice.id
        problem = nil
    }

    func showAllForms() {
        guard !isWorking else { return }
        showsOnlySelected = false
    }

    /// Not while a link is being made: it is for the client on screen, and would come back shown for another.
    func changeClient() {
        guard !isWorking else { return }
        phase = .choosingClient
    }

    /// Back from the client list without choosing (only when there is a client to go back to).
    func keepClient() {
        guard client != nil else { return }
        phase = .choosing
    }

    /// The client she picked; the form stays chosen. One with this form's link already open shows that link.
    func pick(_ picked: Client) {
        guard !isWorking else { return }
        clientID = picked.id
        client = picked
        problem = nil
        phase = .choosing
        visits = []
        visitID = nil
        Task { await loadVisits(of: picked.id) }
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

    /// Pro came back (or ended) while the sheet is open: the same point, with the form she had tapped ready to send.
    func accessChanged() {
        Task { await accessChangedAsync() }
    }

    func accessChangedAsync() async {
        let previous = selectedID
        await reloadChoices(preferredID: wantedID ?? previous)
        if selected?.needsPro == true, wantedID != nil { await reloadChoices(preferredID: previous) }
        guard let wantedID, selectedID == wantedID else { return }
        self.wantedID = nil
        showsOnlySelected = true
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

    /// Makes the link and opens the client's chat with it, in one touch (D163, F4, D179); the share sheet when she has
    /// no number. A link that was already open is only shown: sending at once could send the client the same message
    /// twice.
    func createLinkAsync() async {
        guard !isWorking, let clientID, let choice = selected else { return }
        if choice.needsPro {
            showsPro = true
            return
        }
        isWorking = true
        defer { isWorking = false }
        let wasOpen = await links.hasOpenLink(for: clientID, target: choice.target)
        do {
            let made = try await links.create(for: clientID, target: choice.target, visit: chosenVisit)
            problem = nil
            show(made, reused: wasOpen)
            await loadAddressAsync()
            if !wasOpen, let message { await sender.sendAsync(message.text, to: recipient) }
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

    // MARK: - Private

    private func show(_ link: FormLink, reused: Bool) {
        reusedOpenLink = reused
        address = nil
        errorMessage = nil
        phase = .link(link.id)
        if reused { loadAddress() }
    }

    /// Her visits still to come; the next one is chosen. Unreadable visits leave the link without one.
    private func loadVisits(of clientID: UUID) async {
        let all = (try? await visitsReader(vault, clientID)) ?? []
        guard self.clientID == clientID else { return }
        visits = FormSendVisits.upcoming(all, now: now())
        if visitID == nil || !visits.contains(where: { $0.id == visitID }) {
            visitID = FormSendVisits.preselected(visits)?.id
        }
    }

    private func readForms() async {
        do {
            try await forms?.load()
            formsFailed = false
        } catch {
            formsFailed = true
        }
        await reloadChoices(preferredID: selectedID)
    }

    private func reloadChoices(preferredID: String?) async {
        let health = await links.currentHealthTemplate(professions: professions, localization: localization)
        choices = FormSendChoices.make(
            health: health, forms: forms?.forms ?? [],
            access: forms?.currentAccess ?? FormsAccess(hasPro: false), newFormID: newFormID,
            lastSent: FormSendChoices.lastSent(links.links), purpose: purpose
        )
        let wanted = preferredID ?? unofferedID
        selectedID = FormSendChoices.preselected(in: choices, preferredID: wanted)?.id
        unofferedID = selectedID == nil ? wanted : nil
        if unofferedID != nil { showsOnlySelected = false }
    }
}
